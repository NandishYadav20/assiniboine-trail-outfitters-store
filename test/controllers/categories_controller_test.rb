require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  test "category page loads" do
    category = Category.create!(name: "Show Category")
    get category_path(category)
    assert_response :success
  end
end
