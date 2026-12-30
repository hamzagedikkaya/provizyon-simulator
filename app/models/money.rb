module Money
  InvalidAmount = Class.new(ArgumentError)

  FORMAT = /\A(-?)(\d{1,12})(?:\.(\d{1,2})0*)?\z/

  class << self
    def parse(value)
      match = FORMAT.match(value.is_a?(BigDecimal) ? value.to_s("F") : value.to_s) or raise InvalidAmount, "not an amount with at most two decimals"

      sign, whole, decimals = match.captures
      minor = whole.to_i * 100 + decimals.to_s.ljust(2, "0").to_i
      sign == "-" ? -minor : minor
    end

    # Floats only appear here, at the JSON edge, because gateways send amounts as JSON numbers.
    def to_number(minor)
      minor / 100.0
    end

    def to_plain(minor)
      format("%d.%02d", *minor.divmod(100))
    end

    # 10.50 becomes 10.5 and 10.00 becomes 10.
    def to_shortest(minor) = to_plain(minor).sub(/\.?0+\z/, "")

    # Splits an amount by weight without losing or inventing a single minor unit.
    def allocate(total, weights)
      shares = weights.map { |weight| total * weight / weights.sum }
      by_remainder = weights.each_index.sort_by { |index| -(total * weights[index] % weights.sum) }
      by_remainder.first(total - shares.sum).each { |index| shares[index] += 1 }
      shares
    end
  end
end
