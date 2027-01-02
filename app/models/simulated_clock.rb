class SimulatedClock < Data.define(:speed, :real_anchor, :simulated_anchor)
  SPEEDS = 1..10_000

  def self.start(speed:)
    now = Time.current
    new(speed:, real_anchor: now, simulated_anchor: now)
  end

  def now = simulated_anchor + (Time.current - real_anchor) * speed

  def real_time_for(simulated_time)
    real_anchor + (simulated_time - simulated_anchor) / speed
  end

  def at_speed(new_speed)
    with(speed: new_speed, real_anchor: Time.current, simulated_anchor: now)
  end

  def skip_to(simulated_time)
    with(real_anchor: Time.current, simulated_anchor: [ simulated_time, now ].max)
  end
end
