require "test_helper"

class ProfileTest < ActiveSupport::TestCase
  test "実績は1行1件で、空行を除く" do
    profile = Profile.new(achievements: "実績A\n\n  実績B  \r\n")
    assert_equal [ "実績A", "実績B" ], profile.achievement_list
  end

  test "URL は http(s) のみ許可する" do
    assert_not Profile.new(x_url: "javascript:alert(1)").valid?
    assert Profile.new(x_url: "https://x.com/shelap").valid?
  end

  test "instance は単一レコードを返す" do
    assert_equal Profile.instance, Profile.instance
    assert_equal 1, Profile.count
  end
end
