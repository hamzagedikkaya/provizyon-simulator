module IconsHelper
  ICONS = {
    check: "M3 8.5l3.2 3.2L13 4.8",
    cross: "M4 4l8 8M12 4l-8 8",
    dash: "M3.5 8h9",
    clock: "M8 2.5a5.5 5.5 0 100 11 5.5 5.5 0 000-11M8 5v3.2l2.2 1.3",
    arrow_right: "M2.5 8h11M9.5 4l4 4-4 4",
    chevron: "M4 6l4 4 4-4",
    copy: "M5.5 5.5h7v7h-7zM3.5 10.5v-7h7",
    replay: "M13 8a5 5 0 11-1.6-3.7M13 2.5v3h-3"
  }.freeze

  STROKE = { fill: "none", stroke: "currentColor", "stroke-width": 1.75, "stroke-linecap": "round", "stroke-linejoin": "round" }.freeze

  # Decorative: every icon stands next to a word that says the same.
  def icon(name)
    tag.svg(viewBox: "0 0 16 16", class: "size-4 shrink-0", aria: { hidden: true }, **STROKE) do
      tag.path(d: ICONS.fetch(name))
    end
  end
end
