require "test_helper"

class OrderItemTest < ActiveSupport::TestCase
  test "quantity must be a whole number greater than zero" do
    item = OrderItem.new(quantity: 0, unit_price: 10)
    item.valid?
    assert_not_empty item.errors[:quantity]
  end

  test "unit price must be greater than zero" do
    item = OrderItem.new(quantity: 1, unit_price: 0)
    item.valid?
    assert_not_empty item.errors[:unit_price]
  end
end
