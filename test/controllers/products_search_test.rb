require "test_helper"

class ProductsSearchTest < ActionDispatch::IntegrationTest
  setup do
    category = Category.create!(name: "Search Category")
    Product.create!(category: category, name: "Blue Rain Jacket", sku: "SRCH-1", description: "Waterproof", price: 50, stock_quantity: 2)
    Product.create!(category: category, name: "Red Tent", sku: "SRCH-2", description: "Shelter", price: 80, stock_quantity: 2)
  end

  test "search finds products by keyword" do
    get search_products_path, params: { q: "jacket" }
    assert_response :success
    assert_match "Blue Rain Jacket", response.body
    assert_no_match "Red Tent", response.body
  end
end
