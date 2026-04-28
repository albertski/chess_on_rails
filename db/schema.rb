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

ActiveRecord::Schema[8.1].define(version: 2026_04_23_035107) do
  create_table "gameplays", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "match_id", null: false
    t.integer "side", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["match_id", "side"], name: "index_gameplays_on_match_id_and_side", unique: true
    t.index ["match_id"], name: "index_gameplays_on_match_id"
    t.index ["user_id"], name: "index_gameplays_on_user_id"
  end

  create_table "matches", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "draw_offerer_id"
    t.string "name"
    t.string "result"
    t.integer "status"
    t.datetime "updated_at", null: false
    t.integer "winning_user_id"
  end

  create_table "moves", force: :cascade do |t|
    t.boolean "castled", default: false
    t.datetime "created_at", null: false
    t.boolean "en_passant", default: false
    t.string "from_coord", limit: 2, null: false
    t.integer "match_id", null: false
    t.string "notation", limit: 10
    t.string "promotion_choice", limit: 1
    t.string "to_coord", limit: 2, null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["match_id", "created_at"], name: "index_moves_on_match_id_and_created_at"
    t.index ["match_id"], name: "index_moves_on_match_id"
    t.index ["user_id"], name: "index_moves_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.string "token", null: false
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.integer "user_id", null: false
    t.index ["token"], name: "index_sessions_on_token", unique: true
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "password_digest"
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "gameplays", "matches"
  add_foreign_key "gameplays", "users"
  add_foreign_key "moves", "matches"
  add_foreign_key "moves", "users"
  add_foreign_key "sessions", "users"
end
