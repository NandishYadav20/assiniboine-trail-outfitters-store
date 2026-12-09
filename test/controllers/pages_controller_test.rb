require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home page loads" do
    get root_path
    assert_response :success
  end

  test "about page loads" do
    get about_path
    assert_response :success
  end
end
