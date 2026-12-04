class Profile < ApplicationRecord
  SNS = [
    { key: :x, label: "X" },
    { key: :youtube, label: "YouTube" },
    { key: :niconico, label: "ニコニコ" }
  ].freeze

  # プロフィール画像が未登録のときに表示する app/assets/images 内の画像。seeds の初期登録にも使う
  DEFAULT_IMAGE = "profile.png".freeze

  has_one_attached :image

  validates :x_url, :youtube_url, :niconico_url, http_url: true, length: { maximum: 255 }
  validates :image, image: true

  def self.instance
    first_or_create!
  end

  def achievement_list
    achievements.to_s.lines.map(&:strip).compact_blank
  end

  def sns_links
    SNS.filter_map { |sns| sns.merge(url: public_send("#{sns[:key]}_url")) if public_send("#{sns[:key]}_url").present? }
  end
end
