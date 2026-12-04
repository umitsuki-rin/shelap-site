class SiteSetting < ApplicationRecord
  # トップ画像が未登録のときに表示する app/assets/images 内の画像（ファイル名は要確認）
  DEFAULT_TOP_IMAGE = "top_default.png".freeze

  has_one_attached :top_image

  validates :top_image, image: true

  def self.instance
    first_or_create!
  end

  def self.default_top_image_available?
    Rails.application.assets.load_path.find(DEFAULT_TOP_IMAGE).present?
  end
end
