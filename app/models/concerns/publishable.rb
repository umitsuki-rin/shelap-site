# 下書き / 公開の状態と、公開側で表示してよいレコードの絞り込み
module Publishable
  extend ActiveSupport::Concern

  class_methods do
    # date_column: 公開日として扱うカラム（未来日のものは公開側に出さない）
    def publishable_by(date_column)
      enum :status, { draft: 0, published: 1 }, default: :draft, validate: true

      scope :visible, -> { published.where(date_column => ..Date.current).order(date_column => :desc, id: :desc) }
    end
  end
end
