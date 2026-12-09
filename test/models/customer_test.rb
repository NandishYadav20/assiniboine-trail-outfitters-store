require "test_helper"

class CustomerTest < ActiveSupport::TestCase
  setup do
    @province = Province.create!(name: "Manitoba", code: "MB", gst: 0.05, pst: 0.07, hst: 0)
    @customer = Customer.new(province: @province, first_name: "Ann", last_name: "Lee", email: "ann@example.com", address_line: "1 Main St", city: "Winnipeg", postal_code: "R3C 1A1")
  end

  test "valid customer saves" do
    assert @customer.valid?
  end

  test "postal code must be Canadian" do
    @customer.postal_code = "12345"
    assert_not @customer.valid?
  end

  test "email must be valid" do
    @customer.email = "bad"
    assert_not @customer.valid?
  end
end
