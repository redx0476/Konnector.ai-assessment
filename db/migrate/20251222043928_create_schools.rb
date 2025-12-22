class CreateSchools < ActiveRecord::Migration[8.1]
  def change
    create_table :schools do |t|
      t.string :name
      t.text :address
      t.string :contact_email
      t.string :contact_phone

      t.timestamps
    end

    add_index :schools, :name, unique: true
    add_index :schools, :contact_email
  end
end
