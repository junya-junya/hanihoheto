class Profile < ApplicationRecord
  belongs_to :user, inverse_of: :profile

  normalizes :display_name, :location, :occupation, with: ->(value) { value.to_s.squish.presence }
  normalizes :website, with: ->(value) { value.to_s.strip.presence }
  normalizes :bio, with: ->(value) { value.to_s.strip.presence }

  validates :display_name, presence: true, length: { maximum: 50 }
  validates :bio, length: { maximum: 300 }
  validates :location, length: { maximum: 80 }
  validates :occupation, length: { maximum: 80 }
  validates :website, length: { maximum: 255 }
  validates :user_id, uniqueness: true
  validate :website_must_be_valid

  scope :excluding_user, ->(user) { user.present? ? where.not(user_id: user.id) : all }
  scope :ordered, -> { order(:display_name, :id) }

  def self.directory_for(user)
    includes(:user).excluding_user(user).ordered
  end

  def website_url
    return if website.blank?

    website.match?(%r{\Ahttps?://}i) ? website : "https://#{website}"
  end

  private

  def website_must_be_valid
    return if website.blank?

    uri = URI.parse(website_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present? && uri.host.exclude?(" ")

    errors.add(:website, "は有効なURLを入力してください")
  rescue URI::InvalidURIError
    errors.add(:website, "は有効なURLを入力してください")
  end
end
