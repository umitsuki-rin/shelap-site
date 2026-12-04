require "test_helper"

class PublicPagesTest < ActionDispatch::IntegrationTest
  setup do
    @song = Song.create!(title: "公開曲", released_on: Date.current, status: :published, description: "詳細 https://example.com")
    @draft_song = Song.create!(title: "下書き曲", released_on: Date.current)
    @future_song = Song.create!(title: "未来曲", released_on: 1.day.from_now, status: :published)
    @news = News.create!(title: "公開ニュース", published_on: Date.current, status: :published, body: "<b>本文</b>")
    @draft_news = News.create!(title: "下書きニュース", published_on: Date.current)
  end

  test "トップページには公開中のものだけ表示する" do
    get root_path
    assert_response :success
    assert_select "body", text: /公開曲/
    assert_select "body", text: /公開ニュース/
    assert_no_match "下書き曲", response.body
    assert_no_match "未来曲", response.body
    assert_no_match "下書きニュース", response.body
  end

  test "楽曲の詳細では説明文の URL がリンクになる" do
    get song_path(@song)
    assert_response :success
    assert_select "a[href='https://example.com'][target='_blank'][rel='noopener noreferrer']"
  end

  test "下書き・未来の楽曲は詳細を表示しない" do
    get song_path(@draft_song)
    assert_response :not_found
    get song_path(@future_song)
    assert_response :not_found
  end

  test "お知らせの本文の HTML はエスケープする" do
    get news_path(@news)
    assert_response :success
    assert_select "article b", count: 0
    assert_match "&lt;b&gt;本文&lt;/b&gt;", response.body
  end

  test "下書きのお知らせは詳細を表示しない" do
    get news_path(@draft_news)
    assert_response :not_found
  end

  test "一覧ページとプライバシーポリシー" do
    get songs_path
    assert_response :success
    get news_index_path
    assert_response :success
    get privacy_path
    assert_response :success
  end

  test "料金表は公開中のときだけトップに表示する" do
    price_list = PriceList.instance
    price_list.update!(body: "| プラン | 料金 |\n| --- | --- |\n| フル | 30,000円 |", status: :draft)

    get root_path
    assert_select "section#price", count: 0
    assert_select "a[href='/#price']", count: 0

    price_list.update!(status: :published)
    get root_path
    assert_select "section#price table td", text: "30,000円"
    assert_select "a[href='/#price']", text: "PRICE"
  end
end
