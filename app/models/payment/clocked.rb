module Payment::Clocked
  extend ActiveSupport::Concern

  included do
    composed_of :clock, class_name: "SimulatedClock", mapping: {
      clock_speed: :speed, clock_real_anchor: :real_anchor, clock_simulated_anchor: :simulated_anchor
    }, constructor: ->(speed, real_anchor, simulated_anchor) { SimulatedClock.new(speed:, real_anchor:, simulated_anchor:) }

    validates :clock_speed, numericality: { in: SimulatedClock::SPEEDS }
  end
end
