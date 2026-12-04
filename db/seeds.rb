# 管理者アカウント（ログイン ID / パスワードは環境変数で渡す）
admin_id = ENV["ADMIN_USER_ID"].presence
admin_pass = ENV["ADMIN_USER_PASS"].presence
if admin_id && admin_pass
  user = User.find_or_initialize_by(email_address: admin_id)
  user.update!(password: admin_pass)
  puts "管理者アカウント #{admin_id} を作成・更新しました"
else
  puts "ADMIN_USER_ID / ADMIN_USER_PASS が未設定のため、管理者アカウントは作成しませんでした"
end

# 単一レコード
SiteSetting.instance
PriceList.instance

profile = Profile.instance
unless profile.image.attached?
  profile.image.attach(io: File.open(Rails.root.join("app/assets/images", Profile::DEFAULT_IMAGE)), filename: Profile::DEFAULT_IMAGE, content_type: "image/png")
end

# 開発環境のみ、表示確認用のサンプルデータ
if Rails.env.development?
  if profile.body.blank?
    profile.update!(
      body: "ボカロPのしぇらぴぃです。\nここにプロフィール文が入ります。（サンプル）",
      achievements: "サンプル実績 1\nサンプル実績 2\nサンプル実績 3",
      x_url: "https://x.com/",
      youtube_url: "https://www.youtube.com/",
      niconico_url: "https://www.nicovideo.jp/"
    )
  end

  price_list = PriceList.instance
  if price_list.body.blank?
    price_list.update!(
      status: :published,
      body: <<~MARKDOWN
        ## 楽曲制作（サンプル）

        | プラン | 内容 | 料金 |
        | --- | --- | ---: |
        | ショート | 1分程度 | 10,000円〜 |
        | フル | 3〜4分 | 30,000円〜 |

        ## 歌唱MIX（サンプル）

        - 納期：約2週間
        - 修正：2回まで無料

        MIX の実績は [こちらの再生リスト](https://www.youtube.com/) からご覧いただけます。
      MARKDOWN
    )
  end

  if Song.none?
    1.upto(4) do |i|
      Song.create!(
        title: "サンプル楽曲 #{i}",
        released_on: Date.current - (5 - i).months,
        description: "サンプル楽曲 #{i} の詳細です。\n詳しくは https://example.com をご覧ください。",
        youtube_url: "https://www.youtube.com/",
        niconico_url: ("https://www.nicovideo.jp/" if i.odd?),
        spotify_url: ("https://open.spotify.com/" if i.even?),
        status: :published
      )
    end
  end

  if News.none?
    1.upto(4) do |i|
      News.create!(
        title: "サンプルのお知らせ #{i}",
        published_on: Date.current - (5 - i).weeks,
        body: "サンプルのお知らせ #{i} の本文です。\nhttps://example.com",
        status: :published
      )
    end
  end
end
