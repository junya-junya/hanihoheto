class CreateContactRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :contact_requests do |t|
      t.references :sender,
        null: false,
        foreign_key: { to_table: :users, name: "fk_contact_requests_sender_id" },
        index: { name: "index_contact_requests_on_sender_id" }
      t.references :receiver,
        null: false,
        foreign_key: { to_table: :users, name: "fk_contact_requests_receiver_id" },
        index: { name: "index_contact_requests_on_receiver_id" }
      t.text :message, null: false
      t.string :status, null: false

      t.timestamps null: false
    end

    add_check_constraint :contact_requests,
      "status IN ('pending', 'approved')",
      name: "contact_requests_status_check"
    add_check_constraint :contact_requests,
      "sender_id <> receiver_id",
      name: "contact_requests_sender_receiver_check"
    add_check_constraint :contact_requests,
      "char_length(btrim(message)) > 0",
      name: "contact_requests_message_present_check"
    add_index :contact_requests,
      [:sender_id, :receiver_id],
      unique: true,
      where: "status = 'pending'",
      name: "index_contact_requests_on_pending_sender_and_receiver"
  end
end
