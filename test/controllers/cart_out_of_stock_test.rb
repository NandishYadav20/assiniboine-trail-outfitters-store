require "test_helper"

class CartOutOfStockTest < ActionDispatch::IntegrationTest
  test "out of stock product is not added to the cart" do
    category = Category.create!(name: "Empty Category")
    product = Product.create!(category: category, name: "Sold Out Tent", sku: "EMPTY-1", description: "Tent", price: 200, stock_quantity: 0)

    post cart_items_path, params: { product_id: product.id, quantity: 1 }
    assert_redirected_to product_path(product)
    assert_empty(session[:cart] || {})
  end
end
