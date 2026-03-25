class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_one :profile, dependent: :destroy, inverse_of: :user
  has_many :sent_contact_requests, class_name: "ContactRequest", foreign_key: :sender_id, dependent: :destroy, inverse_of: :sender
  has_many :received_contact_requests, class_name: "ContactRequest", foreign_key: :receiver_id, dependent: :destroy, inverse_of: :receiver

  normalizes :email, with: ->(value) { value.to_s.strip.downcase }

  after_create :ensure_profile!

  private

  def ensure_profile!
    create_profile!(display_name: default_display_name) unless profile
  end

  def default_display_name
    email.to_s.split("@").first.to_s.tr("._", " ").squish.titleize.presence || "新しいユーザー"
  end
end
