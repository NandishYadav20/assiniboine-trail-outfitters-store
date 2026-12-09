require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "home page loads" do
    get root_path
    assert_response :success
  end

  test "about page loads" do
    Page.create!(slug: "about", title: "About Us", body: "About text")
    get about_path
    assert_response :success
  end
end