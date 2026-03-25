class Profile < ApplicationRecord
  belongs_to :user, inverse_of: :profile

  normalizes :display_name, :location, :occupation, :website, with: ->(value) { value.to_s.squish.presence }
  normalizes :bio, with: ->(value) { value.to_s.strip.presence }

  validates :display_name, presence: true, length: { maximum: 50 }
  validates :bio, length: { maximum: 300 }
  validates :location, length: { maximum: 80 }
  validates :occupation, length: { maximum: 80 }
  validates :website, length: { maximum: 255 }
  validates :user_id, uniqueness: true

  scope :excluding_user, ->(user) { user.present? ? where.not(user_id: user.id) : all }
  scope :ordered, -> { order(:display_name, :id) }

  def self.directory_for(user)
    includes(:user).excluding_user(user).ordered
  end

  def website_url
    return if website.blank?

    website.match?(%r{\Ahttps?://}) ? website : "https://#{website}"
  end
end
