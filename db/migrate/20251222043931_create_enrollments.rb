class CreateEnrollments < ActiveRecord::Migration[8.1]
  def change
    create_table :enrollments do |t|
      t.references :batch, null: false, foreign_key: true
      t.references :student, foreign_key: { to_table: :users }, null: false
      t.integer :status
      t.integer :progress
      t.datetime :request_date
      t.datetime :approved_at
      # t.references :approved_by, null: false, foreign_key: true
      t.references :approved_by, foreign_key: { to_table: :users }


      t.timestamps
    end
    add_index :enrollments, [ :batch_id, :student_id ], unique: true
    add_index :enrollments, :status
    add_index :enrollments, :request_date
  end
end
