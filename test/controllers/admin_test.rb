require "test_helper"

class AdminTest < ActionDispatch::IntegrationTest
  test "未ログインならログイン画面へ" do
    get admin_root_path
    assert_redirected_to new_session_path
  end

  test "ログイン後は管理画面を表示できる" do
    sign_in_as users(:one)
    Song.create!(title: "曲", released_on: Date.current)
    News.create!(title: "お知らせ", published_on: Date.current)
    Contact.create!(name: "名前", email: "a@example.com", body: "内容")

    [ admin_root_path, admin_site_setting_path, edit_admin_site_setting_path, admin_profile_path, edit_admin_profile_path,
      admin_songs_path, new_admin_song_path, edit_admin_song_path(Song.last),
      admin_news_index_path, new_admin_news_path, edit_admin_news_path(News.last),
      admin_contacts_path, admin_contact_path(Contact.last) ].each do |path|
      get path
      assert_response :success, path
    end
  end

  test "楽曲を下書き保存・公開できる" do
    sign_in_as users(:one)

    post admin_songs_path, params: { song: { title: "新曲", released_on: Date.current, status: "draft" } }
    assert_redirected_to admin_songs_path
    song = Song.last
    assert song.draft?

    patch admin_song_path(song), params: { song: { status: "published" } }
    assert song.reload.published?
  end

  test "お知らせを作成・削除できる" do
    sign_in_as users(:one)

    post admin_news_index_path, params: { news: { title: "お知らせ", published_on: Date.current, status: "published" } }
    assert_redirected_to admin_news_index_path
    assert News.last.published?

    delete admin_news_path(News.last)
    assert_equal 0, News.count
  end

  test "お問い合わせの対応済みを切り替えられる" do
    sign_in_as users(:one)
    contact = Contact.create!(name: "名前", email: "a@example.com", body: "内容")

    patch admin_contact_path(contact)
    assert contact.reload.responded?
    patch admin_contact_path(contact)
    assert_not contact.reload.responded?
  end
end
