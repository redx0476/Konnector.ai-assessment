class AddSchoolToUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference :users, :school, null: true, foreign_key: true
  end
end
