class AllowGuestCustomers < ActiveRecord::Migration[7.2]
  def change
    change_column_null :customers, :user_id, true
    change_column_null :users, :province_id, true
  end
end
