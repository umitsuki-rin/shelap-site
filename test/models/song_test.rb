require "test_helper"

class SongTest < ActiveSupport::TestCase
  def build_song(**attrs)
    Song.new(title: "曲", released_on: Date.current, **attrs)
  end

  test "初期状態は下書き" do
    assert build_song.draft?
  end

  test "タイトルとリリース日は必須" do
    song = Song.new
    assert_not song.valid?
    assert song.errors.of_kind?(:title, :blank)
    assert song.errors.of_kind?(:released_on, :blank)
  end

  test "URL は http(s) のみ許可する" do
    assert build_song(youtube_url: "https://www.youtube.com/watch?v=x").valid?
    assert build_song(spotify_url: "http://example.com").valid?
    assert_not build_song(niconico_url: "javascript:alert(1)").valid?
    assert_not build_song(niconico_url: "ftp://example.com").valid?
    assert_not build_song(niconico_url: "example.com").valid?
  end

  test "不正なステータスはエラーになる" do
    assert_not build_song(status: "unknown").valid?
  end

  test "visible は公開中かつリリース日が今日以前のものを新しい順に返す" do
    old = build_song(released_on: 2.days.ago, status: :published).tap(&:save!)
    today = build_song(released_on: Date.current, status: :published).tap(&:save!)
    build_song(released_on: 1.day.from_now, status: :published).save!
    build_song(released_on: 1.day.ago, status: :draft).save!

    assert_equal [ today, old ], Song.visible.to_a
  end

  test "streaming_links は URL が登録されたサービスだけ返す" do
    song = build_song(youtube_url: "https://www.youtube.com/")
    assert_equal [ :youtube ], song.streaming_links.map { |s| s[:key] }
  end
end
