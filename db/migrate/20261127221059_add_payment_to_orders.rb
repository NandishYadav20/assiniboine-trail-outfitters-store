class AddPaymentToOrders < ActiveRecord::Migration[7.2]
  def change
    add_column :orders, :payment_id, :string
    add_column :orders, :paid_at, :datetime
  end
end
