# Browsers and HTTP clients accept a letter like ö in a path. Ruby's URI does not, so it is encoded first.
module HttpUrl
  class << self
    def parse(text)
      uri = URI.parse(ascii(text))
      uri if uri.is_a?(URI::HTTP) && uri.host.present?
    rescue URI::InvalidURIError
      nil
    end

    private
      def ascii(text) = text.to_s.gsub(/[^[:ascii:]]/) { |letter| ERB::Util.url_encode(letter) }
  end
end
