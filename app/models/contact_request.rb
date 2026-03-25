class ContactRequest < ApplicationRecord
  belongs_to :sender, class_name: "User", inverse_of: :sent_contact_requests
  belongs_to :receiver, class_name: "User", inverse_of: :received_contact_requests

  normalizes :message, with: ->(value) { value.to_s.strip }
end
