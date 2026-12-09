require "test_helper"

class ProductTest < ActiveSupport::TestCase
  setup do
    @category = Category.create!(name: "Test Category")
    @product = Product.new(category: @category, name: "Test Product", sku: "TEST-1", description: "Desc", price: 10, stock_quantity: 3)
  end

  test "valid product saves" do
    assert @product.valid?
  end

  test "name is required" do
    @product.name = nil
    assert_not @product.valid?
  end

  test "sku must be unique" do
    @product.save!
    assert_not @product.dup.valid?
  end

  test "price must be greater than zero" do
    @product.price = 0
    assert_not @product.valid?
  end

  test "sale price must be below regular price" do
    @product.sale_price = 10
    assert_not @product.valid?
    assert_includes @product.errors[:sale_price], "must be less than the regular price"
  end

  test "stock cannot be negative" do
    @product.stock_quantity = -1
    assert_not @product.valid?
  end
end
