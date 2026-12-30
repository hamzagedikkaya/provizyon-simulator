RSpec.describe Money do
  it "reads decimal amounts into minor units" do
    amounts = { "10" => 1000, "10.5" => 1050, "10.50" => 1050, "10.5000" => 1050, "0.01" => 1, BigDecimal("19.99") => 1999, 7 => 700, "-1.5" => -150, BigDecimal("-0.01") => -1 }

    expect(amounts.keys.map { |amount| described_class.parse(amount) }).to eq(amounts.values)
  end

  it "refuses anything that would have to be rounded or guessed" do
    [ "10.555", "--1", "- 1", "1,5", "1e3", "", nil, "abc", "10.", "9" * 13, "10\n" ].each do |amount|
      expect { described_class.parse(amount) }.to raise_error(Money::InvalidAmount), "accepted #{amount.inspect}"
    end
  end

  it "splits an amount without losing or inventing a minor unit" do
    100.times do
      weights = Array.new(rand(1..6)) { rand(1..10_000) }
      total = rand(1..100_000)

      expect(described_class.allocate(total, weights).sum).to eq(total)
    end
  end

  it "gives the leftover units to the largest remainders" do
    expect(described_class.allocate(100, [ 1, 1, 1 ])).to eq([ 34, 33, 33 ])
    expect(described_class.allocate(110_50, [ 70_00, 30_00 ])).to eq([ 77_35, 33_15 ])
  end
end
