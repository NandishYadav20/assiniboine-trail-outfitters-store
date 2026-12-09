require "test_helper"

class CartAddTest < ActionDispatch::IntegrationTest
  setup do
    category = Category.create!(name: "Cart Category")
    @product = Product.create!(category: category, name: "Cart Boot", sku: "CART-1", description: "Boot", price: 90, stock_quantity: 4)
  end

  test "adding a product puts it in the cart" do
    post cart_items_path, params: { product_id: @product.id, quantity: 2 }
    assert_redirected_to cart_path
    assert_equal 2, session[:cart][@product.id.to_s]
  end
end
