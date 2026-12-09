require "test_helper"

class AdminLoginTest < ActionDispatch::IntegrationTest
  test "admin login page loads" do
    get new_admin_session_path
    assert_response :success
  end
end
