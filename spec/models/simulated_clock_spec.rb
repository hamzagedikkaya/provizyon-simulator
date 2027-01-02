RSpec.describe SimulatedClock do
  let(:start) { Time.utc(2026, 1, 1, 12) }

  before { travel_to(start) }

  it "lets 15 minutes pass in one second at 900 times the speed" do
    clock = described_class.start(speed: 900)
    travel 1.second

    expect(clock.now).to eq(start + 15.minutes)
  end

  it "says when a simulated moment happens in real time" do
    expect(described_class.start(speed: 900).real_time_for(start + 45.minutes)).to eq(start + 3.seconds)
  end

  it "keeps the simulated time that has already passed when the speed changes" do
    clock = described_class.start(speed: 60)
    travel 10.seconds
    slower = clock.at_speed(1)
    travel 5.seconds

    expect(slower.now).to eq(start + 10.minutes + 5.seconds)
  end

  it "skips forward but never back" do
    clock = described_class.start(speed: 1)

    expect(clock.skip_to(start + 1.hour).now).to eq(start + 1.hour)
    expect(clock.skip_to(start - 1.hour).now).to eq(start)
  end
end
