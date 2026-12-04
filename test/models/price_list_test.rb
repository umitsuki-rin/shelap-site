require "test_helper"

class PriceListTest < ActiveSupport::TestCase
  test "初期状態は下書き" do
    assert PriceList.new.draft?
  end

  test "公開中で本文があるときだけ表示する" do
    assert_not PriceList.new(status: :published, body: "").visible?
    assert_not PriceList.new(status: :draft, body: "料金").visible?
    assert PriceList.new(status: :published, body: "料金").visible?
  end

  test "instance は単一レコードを返す" do
    assert_equal PriceList.instance, PriceList.instance
    assert_equal 1, PriceList.count
  end
end
