# http:// または https:// で始まる URL のみ許可する
class HttpUrlValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return if value.blank?

    uri = URI.parse(value)
    unless uri.is_a?(URI::HTTP) && uri.host.present?
      record.errors.add(attribute, "は http:// または https:// で始まる URL を入力してください")
    end
  rescue URI::InvalidURIError
    record.errors.add(attribute, "は http:// または https:// で始まる URL を入力してください")
  end
end
