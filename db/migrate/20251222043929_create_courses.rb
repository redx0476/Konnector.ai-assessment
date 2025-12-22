class CreateCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :courses do |t|
      t.references :school, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.integer :duration_weeks

      t.timestamps
    end
    add_index :courses, [ :school_id, :name ], unique: true
  end
end
