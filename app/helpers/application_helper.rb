module ApplicationHelper
  def page_title(title)
    content_for(:title, "#{title} · #{t("brand")}")
    title
  end

  def theme = cookies[:provizyon_theme].presence_in(PreferencesController::THEMES) || "system"

  def gateway_name(key) = t("gateways.#{key}")

  def nav_link(text, path, active:)
    colours = active ? "border-gateway text-ink" : "border-transparent text-muted hover:text-ink"
    link_to text, path, aria: { current: ("page" if active) },
      class: "border-b-2 px-1 py-3 text-sm font-medium whitespace-nowrap focus-visible:-outline-offset-2 #{colours}"
  end
end
