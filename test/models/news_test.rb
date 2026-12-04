require "test_helper"

class NewsTest < ActiveSupport::TestCase
  test "タイトルと公開日は必須" do
    news = News.new
    assert_not news.valid?
    assert news.errors.of_kind?(:title, :blank)
    assert news.errors.of_kind?(:published_on, :blank)
  end

  test "visible は公開中かつ公開日が今日以前のものだけ返す" do
    visible = News.create!(title: "公開", published_on: Date.current, status: :published)
    News.create!(title: "未来", published_on: 1.day.from_now, status: :published)
    News.create!(title: "下書き", published_on: 1.day.ago)

    assert_equal [ visible ], News.visible.to_a
  end
end
