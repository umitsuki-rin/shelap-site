# Active Storage の添付ファイルが画像であることを確認する
class ImageValidator < ActiveModel::EachValidator
  CONTENT_TYPES = %w[image/png image/jpeg image/gif image/webp].freeze

  def validate_each(record, attribute, value)
    return unless value.attached?
    return if CONTENT_TYPES.include?(value.blob.content_type)

    record.errors.add(attribute, "は PNG / JPEG / GIF / WebP の画像を選択してください")
  end
end
