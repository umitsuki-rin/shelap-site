class Song < ApplicationRecord
  include Publishable

  STREAMING_SERVICES = [
    { key: :niconico, label: "ニコニコ" },
    { key: :youtube, label: "YouTube" },
    { key: :spotify, label: "Spotify" }
  ].freeze

  publishable_by :released_on

  has_one_attached :jacket

  validates :title, presence: true, length: { maximum: 255 }
  validates :released_on, presence: true
  validates :niconico_url, :youtube_url, :spotify_url, http_url: true, length: { maximum: 255 }
  validates :jacket, image: true

  def streaming_links
    STREAMING_SERVICES.filter_map { |service| service.merge(url: public_send("#{service[:key]}_url")) if public_send("#{service[:key]}_url").present? }
  end
end
