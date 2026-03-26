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

ActiveRecord::Schema[8.1].define(version: 2026_03_26_114620) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "categories", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position", default: 0
    t.datetime "updated_at", null: false
  end

  create_table "categories_listings", id: false, force: :cascade do |t|
    t.bigint "category_id", null: false
    t.bigint "listing_id", null: false
    t.index ["category_id", "listing_id"], name: "index_categories_listings_on_category_id_and_listing_id"
    t.index ["listing_id", "category_id"], name: "index_categories_listings_on_listing_id_and_category_id", unique: true
  end

  create_table "double_entry_account_balances", force: :cascade do |t|
    t.string "account", null: false
    t.bigint "balance", null: false
    t.datetime "created_at", null: false
    t.string "scope"
    t.datetime "updated_at", null: false
    t.index ["account"], name: "index_account_balances_on_account"
    t.index ["scope", "account"], name: "index_account_balances_on_scope_and_account", unique: true
  end

  create_table "double_entry_line_checks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "errors_found", null: false
    t.bigint "last_line_id", null: false
    t.text "log"
    t.datetime "updated_at", null: false
    t.index ["created_at", "last_line_id"], name: "line_checks_created_at_last_line_id_idx"
  end

  create_table "double_entry_lines", force: :cascade do |t|
    t.string "account", null: false
    t.bigint "amount", null: false
    t.bigint "balance", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.bigint "detail_id"
    t.string "detail_type"
    t.jsonb "metadata"
    t.string "partner_account", null: false
    t.bigint "partner_id"
    t.string "partner_scope"
    t.string "scope"
    t.datetime "updated_at", null: false
    t.index ["account", "code", "created_at"], name: "lines_account_code_created_at_idx"
    t.index ["account", "created_at"], name: "lines_account_created_at_idx"
    t.index ["scope", "account", "created_at"], name: "lines_scope_account_created_at_idx"
    t.index ["scope", "account", "id"], name: "lines_scope_account_id_idx"
  end

  create_table "exchanges", force: :cascade do |t|
    t.datetime "cancelled_at"
    t.datetime "completed_at"
    t.datetime "confirmed_by_provider_at"
    t.datetime "confirmed_by_receiver_at"
    t.datetime "created_at", null: false
    t.bigint "created_by_id", null: false
    t.text "description"
    t.decimal "hours", precision: 5, scale: 2, null: false
    t.bigint "listing_id"
    t.bigint "provider_id", null: false
    t.bigint "receiver_id", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["created_by_id"], name: "index_exchanges_on_created_by_id"
    t.index ["listing_id"], name: "index_exchanges_on_listing_id"
    t.index ["provider_id"], name: "index_exchanges_on_provider_id"
    t.index ["receiver_id"], name: "index_exchanges_on_receiver_id"
    t.index ["status", "provider_id"], name: "index_exchanges_on_status_and_provider_id"
    t.index ["status", "receiver_id"], name: "index_exchanges_on_status_and_receiver_id"
    t.index ["status"], name: "index_exchanges_on_status"
  end

  create_table "identities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name"
    t.string "provider", null: false
    t.string "uid", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["provider", "uid"], name: "index_identities_on_provider_and_uid", unique: true
    t.index ["user_id"], name: "index_identities_on_user_id"
  end

  create_table "installations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.decimal "seed_balance", precision: 5, scale: 2, default: "0.0", null: false
    t.string "site_name", default: "TrocOS", null: false
    t.string "site_url"
    t.datetime "updated_at", null: false
  end

  create_table "interests", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "listing_id", null: false
    t.text "message"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["listing_id"], name: "index_interests_on_listing_id"
    t.index ["user_id", "listing_id"], name: "index_interests_on_user_id_and_listing_id", unique: true
    t.index ["user_id"], name: "index_interests_on_user_id"
  end

  create_table "listings", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "kind", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["active"], name: "index_listings_on_active_true", where: "(active = true)"
    t.index ["user_id"], name: "index_listings_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true, null: false
    t.text "bio"
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "external_profile_url"
    t.string "locale", default: "en", null: false
    t.string "name", default: "", null: false
    t.string "password_digest", null: false
    t.integer "role", default: 0, null: false
    t.string "theme", default: "system", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_users_on_active_true", where: "(active = true)"
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "exchanges", "listings"
  add_foreign_key "exchanges", "users", column: "created_by_id"
  add_foreign_key "exchanges", "users", column: "provider_id"
  add_foreign_key "exchanges", "users", column: "receiver_id"
  add_foreign_key "identities", "users"
  add_foreign_key "interests", "listings"
  add_foreign_key "interests", "users"
  add_foreign_key "listings", "users"
  add_foreign_key "sessions", "users"
end
