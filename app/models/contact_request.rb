class ContactRequest < ApplicationRecord
  class DuplicatePendingRequestError < StandardError; end
  class AlreadyApprovedError < StandardError; end
  DUPLICATE_PENDING_REQUEST_MESSAGE = "すでにコンタクト申請を送っています。".freeze

  belongs_to :sender, class_name: "User", inverse_of: :sent_contact_requests
  belongs_to :receiver, class_name: "User", inverse_of: :received_contact_requests

  enum :status, { pending: "pending", approved: "approved" }, scopes: true, validate: true

  normalizes :message, with: ->(value) { value.to_s.strip }

  validates :sender, :receiver, :message, :status, presence: true
  validate :sender_must_differ_from_receiver
  validate :single_pending_request_per_sender_and_receiver, if: :pending?

  after_create_commit :enqueue_requested_notification, if: :pending?
  after_update_commit :enqueue_approved_notification, if: :approved_status_change_committed?

  def self.submit!(sender:, receiver:, message:)
    contact_request = new(
      sender: sender,
      receiver: receiver,
      message: message,
      status: :pending
    )

    transaction do
      contact_request.save!
      Profile.update_counters(receiver.profile.id, received_contact_requests_count: 1)
    end

    contact_request
  rescue ActiveRecord::RecordInvalid => error
    raise DuplicatePendingRequestError, DUPLICATE_PENDING_REQUEST_MESSAGE if duplicate_pending_request_error?(error.record)

    raise
  rescue ActiveRecord::RecordNotUnique
    raise DuplicatePendingRequestError, DUPLICATE_PENDING_REQUEST_MESSAGE
  end

  def approve!
    with_lock do
      raise AlreadyApprovedError, "この申請はすでに承認済みです。" if approved?

      update!(status: :approved)
      Profile.update_counters(receiver.profile.id, approved_contact_requests_count: 1)
    end

    self
  end

  def self.duplicate_pending_request_error?(contact_request)
    contact_request.errors.added?(:base, :duplicate_pending_request)
  end

  private_class_method :duplicate_pending_request_error?

  private

  def sender_must_differ_from_receiver
    return if sender_id.blank? || receiver_id.blank? || sender_id != receiver_id

    errors.add(:receiver, "には自分自身を指定できません")
  end

  def single_pending_request_per_sender_and_receiver
    return if sender_id.blank? || receiver_id.blank?

    existing_pending_requests = self.class.pending.where(sender_id: sender_id, receiver_id: receiver_id)
    existing_pending_requests = existing_pending_requests.where.not(id: id) if persisted?
    return unless existing_pending_requests.exists?

    errors.add(:base, :duplicate_pending_request, message: DUPLICATE_PENDING_REQUEST_MESSAGE)
  end

  def approved_status_change_committed?
    previous_changes["status"] == [self.class.statuses[:pending], self.class.statuses[:approved]]
  end

  def enqueue_requested_notification
    ContactRequestMailer.with(contact_request: self).requested.deliver_later
  end

  def enqueue_approved_notification
    ContactRequestMailer.with(contact_request: self).approved.deliver_later
  end
end
