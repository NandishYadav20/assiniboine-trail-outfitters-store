require "test_helper"

class TagTest < ActiveSupport::TestCase
  test "name is required" do
    assert_not Tag.new(name: nil).valid?
  end

  test "name cannot be longer than 40 characters" do
    assert_not Tag.new(name: "a" * 41).valid?
  end

  test "name must be unique" do
    Tag.create!(name: "unique-tag-name")
    assert_not Tag.new(name: "unique-tag-name").valid?
  end
end
