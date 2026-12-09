require "test_helper"

class AdminAccessTest < ActionDispatch::IntegrationTest
  test "admin product list redirects to login when logged out" do
    get admin_products_path
    assert_redirected_to new_admin_session_path
  end
end
