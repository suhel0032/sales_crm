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

ActiveRecord::Schema[7.1].define(version: 2026_08_09_061119) do
  create_table "follow_ups", force: :cascade do |t|
    t.integer "lead_id", null: false
    t.date "follow_up_date"
    t.time "follow_up_time"
    t.string "call_status"
    t.text "remarks"
    t.date "next_follow_up_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lead_id"], name: "index_follow_ups_on_lead_id"
  end

  create_table "leads", force: :cascade do |t|
    t.string "name"
    t.string "mobile"
    t.string "email"
    t.string "product"
    t.string "source"
    t.string "status"
    t.string "detaile"
    t.string "assigned_to"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "assigned_to_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "password_digest"
    t.string "role"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "follow_ups", "leads"
end
