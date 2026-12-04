class News < ApplicationRecord
  include Publishable

  publishable_by :published_on

  has_one_attached :image

  validates :title, presence: true, length: { maximum: 255 }
  validates :published_on, presence: true
  validates :image, image: true
end
