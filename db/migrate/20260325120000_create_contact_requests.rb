class CreateContactRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :contact_requests do |t|
      t.bigint :sender_id
      t.bigint :receiver_id
      t.text :message
      t.string :status

      t.timestamps
    end

    add_index :contact_requests, :sender_id
    add_index :contact_requests, :receiver_id
  end
end
