require "test_helper"

class AdminUserTest < ActiveSupport::TestCase
  test "valid admin user saves" do
    assert AdminUser.new(email: "owner@example.com", password: "password123").valid?
  end

  test "email must be valid" do
    assert_not AdminUser.new(email: "not-an-email", password: "password123").valid?
  end

  test "authenticate accepts the right password only" do
    admin = AdminUser.create!(email: "owner@example.com", password: "password123")
    assert_equal admin, admin.authenticate("password123")
    assert_not admin.authenticate("wrong")
  end
end
