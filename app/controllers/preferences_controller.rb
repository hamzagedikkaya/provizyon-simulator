class PreferencesController < ApplicationController
  THEMES = %w[ system light dark ].freeze

  def update
    remember(:locale, I18n.available_locales.map(&:to_s))
    remember(:theme, THEMES)
    redirect_back_or_to root_path
  end

  private
    # Browsers share cookies between all ports of localhost, so a plain name could belong to the shop.
    def remember(name, allowed)
      value = params[name].presence_in(allowed)
      cookies.permanent["provizyon_#{name}"] = { value:, httponly: true, same_site: :lax } if value
    end
end
