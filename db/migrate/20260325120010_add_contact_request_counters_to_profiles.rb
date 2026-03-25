class AddContactRequestCountersToProfiles < ActiveRecord::Migration[7.1]
  def change
    add_column :profiles, :received_contact_requests_count, :integer, default: 0, null: false
    add_column :profiles, :approved_contact_requests_count, :integer, default: 0, null: false
  end
end
