require "test_helper"

class OrderTest < ActiveSupport::TestCase
  setup do
    @province = Province.create!(name: "Manitoba", code: "MB", gst: 0.05, pst: 0.07, hst: 0)
    @customer = Customer.create!(province: @province, first_name: "Ann", last_name: "Lee", email: "ann@example.com", address_line: "1 Main St", city: "Winnipeg", postal_code: "R3C 1A1")
    @order = Order.new(customer: @customer, province: @province, order_number: "ATO-TEST-1", subtotal: 100, total: 112, gst_amount: 5, pst_amount: 7, hst_amount: 0)
  end

  test "valid order saves" do
    assert @order.valid?
  end

  test "status must be one of the allowed statuses" do
    @order.status = "lost"
    assert_not @order.valid?
  end

  test "paid orders need a paid_at time" do
    @order.status = "paid"
    assert_not @order.valid?
    @order.paid_at = Time.current
    assert @order.valid?
  end

  test "tax total adds GST, PST and HST" do
    assert_equal 12, @order.tax_total
  end
end
