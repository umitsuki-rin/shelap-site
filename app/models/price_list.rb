# 料金表（単一レコード）。本文はマークダウンで入力する
class PriceList < ApplicationRecord
  enum :status, { draft: 0, published: 1 }, default: :draft, validate: true

  validates :body, length: { maximum: 20_000 }

  def self.instance
    first_or_create!
  end

  # 公開側に表示するか（公開中で、本文が入力されている）
  def visible?
    published? && body.present?
  end
end
