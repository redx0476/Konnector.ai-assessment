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

ActiveRecord::Schema[8.1].define(version: 2025_12_22_072027) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "batches", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.date "end_date"
    t.integer "max_students"
    t.string "name"
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["course_id", "name"], name: "index_batches_on_course_id_and_name", unique: true
    t.index ["course_id"], name: "index_batches_on_course_id"
    t.index ["end_date"], name: "index_batches_on_end_date"
    t.index ["start_date"], name: "index_batches_on_start_date"
  end

  create_table "courses", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.integer "duration_weeks"
    t.string "name"
    t.bigint "school_id", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id", "name"], name: "index_courses_on_school_id_and_name", unique: true
    t.index ["school_id"], name: "index_courses_on_school_id"
  end

  create_table "enrollments", force: :cascade do |t|
    t.datetime "approved_at"
    t.bigint "approved_by_id"
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.integer "progress"
    t.datetime "request_date"
    t.integer "status"
    t.bigint "student_id", null: false
    t.datetime "updated_at", null: false
    t.index ["approved_by_id"], name: "index_enrollments_on_approved_by_id"
    t.index ["batch_id", "student_id"], name: "index_enrollments_on_batch_id_and_student_id", unique: true
    t.index ["batch_id"], name: "index_enrollments_on_batch_id"
    t.index ["request_date"], name: "index_enrollments_on_request_date"
    t.index ["status"], name: "index_enrollments_on_status"
    t.index ["student_id"], name: "index_enrollments_on_student_id"
  end

  create_table "schools", force: :cascade do |t|
    t.text "address"
    t.string "contact_email"
    t.string "contact_phone"
    t.datetime "created_at", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.index ["contact_email"], name: "index_schools_on_contact_email"
    t.index ["name"], name: "index_schools_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.integer "role", default: 2, null: false
    t.bigint "school_id"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["school_id"], name: "index_users_on_school_id"
  end

  add_foreign_key "batches", "courses"
  add_foreign_key "courses", "schools"
  add_foreign_key "enrollments", "batches"
  add_foreign_key "enrollments", "users", column: "approved_by_id"
  add_foreign_key "enrollments", "users", column: "student_id"
  add_foreign_key "users", "schools"
end
