module Localized
  extend ActiveSupport::Concern

  included do
    around_action :use_locale
  end

  private
    def use_locale(&)
      I18n.with_locale(requested_locale || I18n.default_locale, &)
    end

    def requested_locale
      cookies[:provizyon_locale].presence_in(I18n.available_locales.map(&:to_s))
    end
end
