require "test_helper"

class ProvinceTest < ActiveSupport::TestCase
  test "HST replaces GST and PST when it applies" do
    province = Province.new(name: "Ontario", code: "ON", gst: 0, pst: 0, hst: 0.13)
    assert_equal({ "HST" => 13 }, province.tax_breakdown(100))
  end

  test "GST and PST are split when HST does not apply" do
    province = Province.new(name: "Manitoba", code: "MB", gst: 0.05, pst: 0.07, hst: 0)
    assert_equal({ "GST" => 5, "PST" => 7 }, province.tax_breakdown(100))
  end
end
