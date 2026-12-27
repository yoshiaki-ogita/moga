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

ActiveRecord::Schema[8.1].define(version: 2026_12_28_000100) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "diaries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.date "diary_on", null: false
    t.string "word"
    t.text "must_do"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "mind_grade", limit: 1
    t.string "mind_comment"
    t.string "skill_grade", limit: 1
    t.string "skill_comment"
    t.string "body_grade", limit: 1
    t.string "body_comment"
    t.string "life_grade", limit: 1
    t.string "life_comment"
    t.string "overall_grade", limit: 1
    t.string "overall_comment"
    t.string "redo_1"
    t.string "redo_2"
    t.string "redo_3"
    t.string "redo_4"
    t.string "redo_5"
    t.string "joy"
    t.string "growth"
    t.string "thanks"
    t.index ["user_id", "diary_on"], name: "index_diaries_on_user_id_and_diary_on", unique: true
    t.index ["user_id"], name: "index_diaries_on_user_id"
  end

  create_table "diary_plans", force: :cascade do |t|
    t.bigint "diary_id", null: false
    t.bigint "window_id", null: false
    t.time "starts_at", null: false
    t.time "ends_at", null: false
    t.string "memo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "as_planned", default: false, null: false
    t.time "actual_starts_at"
    t.time "actual_ends_at"
    t.string "outcome", limit: 10
    t.index ["diary_id"], name: "index_diary_plans_on_diary_id"
    t.index ["window_id"], name: "index_diary_plans_on_window_id"
  end

  create_table "entries", force: :cascade do |t|
    t.bigint "window_id", null: false
    t.date "recorded_on", null: false
    t.integer "attempted_count", default: 0, null: false
    t.integer "achieved_count", default: 0, null: false
    t.string "title"
    t.text "body"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["window_id", "recorded_on"], name: "index_entries_on_window_id_and_recorded_on"
    t.index ["window_id"], name: "index_entries_on_window_id"
  end

  create_table "otp_backup_codes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "code_digest", null: false
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "code_digest"], name: "index_otp_backup_codes_on_user_id_and_code_digest", unique: true
  end

  create_table "phases", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "code", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "memo"
    t.index ["user_id", "code"], name: "index_phases_on_user_id_and_code", unique: true
    t.index ["user_id"], name: "index_phases_on_user_id"
  end

  create_table "plans", force: :cascade do |t|
    t.bigint "window_id", null: false
    t.string "title", null: false
    t.datetime "done_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["window_id"], name: "index_plans_on_window_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "kind", null: false
    t.date "starts_on", null: false
    t.string "word"
    t.text "summary"
    t.text "next_goal"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "kind", "starts_on"], name: "index_reviews_on_user_id_and_kind_and_starts_on", unique: true
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "summaries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "span", null: false
    t.date "ends_on", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "span", "ends_on"], name: "index_summaries_on_user_id_and_span_and_ends_on", unique: true
    t.index ["user_id"], name: "index_summaries_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "otp_secret"
    t.datetime "otp_enabled_at"
    t.datetime "otp_last_used_at"
    t.string "family_view_token"
    t.string "family_password_digest"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["family_view_token"], name: "index_users_on_family_view_token", unique: true
  end

  create_table "windows", force: :cascade do |t|
    t.bigint "phase_id", null: false
    t.integer "number", null: false
    t.string "title", null: false
    t.integer "measure", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "target_count"
    t.index ["phase_id", "number"], name: "index_windows_on_phase_id_and_number", unique: true
    t.index ["phase_id"], name: "index_windows_on_phase_id"
  end

  add_foreign_key "diaries", "users"
  add_foreign_key "diary_plans", "diaries"
  add_foreign_key "diary_plans", "windows"
  add_foreign_key "entries", "windows"
  add_foreign_key "otp_backup_codes", "users"
  add_foreign_key "phases", "users"
  add_foreign_key "plans", "windows"
  add_foreign_key "reviews", "users"
  add_foreign_key "summaries", "users"
  add_foreign_key "windows", "phases"
end
