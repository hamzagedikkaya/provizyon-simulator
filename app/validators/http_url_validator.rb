class HttpUrlValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    record.errors.add(attribute, :invalid_url) unless HttpUrl.parse(value.gsub("{reference}", "reference"))
  end
end
