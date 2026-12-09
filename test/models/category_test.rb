require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "name is required" do
    assert_not Category.new(name: nil).valid?
  end

  test "name must be unique" do
    Category.create!(name: "Jackets")
    assert_not Category.new(name: "Jackets").valid?
  end
end
