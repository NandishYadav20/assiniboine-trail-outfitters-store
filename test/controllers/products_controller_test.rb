require "test_helper"

class ProductsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @category = Category.create!(name: "Test Category")
    @product = Product.create!(category: @category, name: "Test Hat", sku: "TEST-HAT", description: "A hat", price: 20, stock_quantity: 5)
  end

  test "product list loads" do
    get products_path
    assert_response :success
  end

  test "product page shows the product name" do
    get product_path(@product)
    assert_response :success
    assert_match "Test Hat", response.body
  end
end
