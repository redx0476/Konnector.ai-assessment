class CreateBatches < ActiveRecord::Migration[8.1]
  def change
    create_table :batches do |t|
      t.references :course, null: false, foreign_key: true
      t.string :name
      t.date :start_date
      t.date :end_date
      t.integer :max_students

      t.timestamps
    end
    add_index :batches, [ :course_id, :name ], unique: true
    add_index :batches, :start_date
    add_index :batches, :end_date
  end
end
