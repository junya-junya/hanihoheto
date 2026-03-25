# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_03_25_120010) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "contact_requests", force: :cascade do |t|
    t.bigint "sender_id", null: false
    t.bigint "receiver_id", null: false
    t.text "message", null: false
    t.string "status", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["receiver_id"], name: "index_contact_requests_on_receiver_id"
    t.index ["sender_id", "receiver_id"], name: "index_contact_requests_on_pending_sender_and_receiver", unique: true, where: "((status)::text = 'pending'::text)"
    t.index ["sender_id"], name: "index_contact_requests_on_sender_id"
    t.check_constraint "char_length(btrim(message)) > 0", name: "contact_requests_message_present_check"
    t.check_constraint "sender_id <> receiver_id", name: "contact_requests_sender_receiver_check"
    t.check_constraint "status::text = ANY (ARRAY['pending'::character varying, 'approved'::character varying]::text[])", name: "contact_requests_status_check"
  end

  create_table "profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "display_name", null: false
    t.text "bio"
    t.string "location"
    t.string "website"
    t.string "occupation"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "received_contact_requests_count", default: 0, null: false
    t.integer "approved_contact_requests_count", default: 0, null: false
    t.index ["user_id"], name: "index_profiles_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "contact_requests", "users", column: "receiver_id", name: "fk_contact_requests_receiver_id"
  add_foreign_key "contact_requests", "users", column: "sender_id", name: "fk_contact_requests_sender_id"
  add_foreign_key "profiles", "users"
end
