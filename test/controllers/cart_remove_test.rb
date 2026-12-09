require "test_helper"

class CartRemoveTest < ActionDispatch::IntegrationTest
  test "removing a product takes it out of the cart" do
    category = Category.create!(name: "Remove Category")
    product = Product.create!(category: category, name: "Remove Sock", sku: "REM-1", description: "Sock", price: 15, stock_quantity: 4)

    post cart_items_path, params: { product_id: product.id, quantity: 1 }
    delete "/cart/items/#{product.id}"
    assert_not_includes (session[:cart] || {}).keys, product.id.to_s
  end
end
