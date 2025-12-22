class ChangeSchoolIdToNullableInUsers < ActiveRecord::Migration[8.1]
  def change
    change_column_null :users, :school_id, true
  end
end
