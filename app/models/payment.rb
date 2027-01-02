class Payment < ApplicationRecord
  include Clocked, Stateful, Chargeable

  belongs_to :merchant
  has_many :items, -> { order(:position) }, class_name: "PaymentItem", dependent: :restrict_with_error, inverse_of: :payment
  has_many :events, -> { order(:id) }, class_name: "PaymentEvent", dependent: :restrict_with_error, inverse_of: :payment

  delegate :adapter, to: :merchant

  attribute :shop_ready_at, default: -> { Time.current }

  def self.open_for(merchant, items: [], **attributes)
    transaction do
      payment = new(merchant:, clock: SimulatedClock.start(speed: 1), requested_minor: attributes[:paid_minor], **attributes)
      payment.items.build(items)
      payment.save!
      payment.record("opened")
      payment
    end
  end

  def hosted? = adapter.hosted_flows.include?(flow)

  def record(kind, subject: nil, at: clock.now, **details)
    events.create!(kind:, subject:, details:, occurred_at: [ at, created_at ].max)
  end
end
