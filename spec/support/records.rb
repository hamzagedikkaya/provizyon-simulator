module Records
  SHOP_URL = "http://shop.test/notifications"

  def create_merchant(gateway = "iyzico", **attributes)
    Merchant.create!(name: "Test shop", gateway:, notification_url: SHOP_URL, **attributes)
  end

  def open_payment(merchant = create_merchant, flow: merchant.adapter.flows.first, price: 100_00, paid: price, prices: [ price ], **attributes)
    shares = Money.allocate(paid, prices)
    items = prices.each_with_index.map do |minor, index|
      { position: index, item_reference: "item-#{index}", price_minor: minor, paid_minor: shares[index] }
    end

    # Delays are drawn from the token. This one repeats with the seed of RSpec.
    Payment.open_for(
      merchant, flow:, token: Random.uuid, reference: "ORDER#{SecureRandom.hex(4)}", currency: "TRY", price_minor: price, paid_minor: paid,
      shop_ready_at: Time.current, success_url: "http://shop.test/return", failure_url: "http://shop.test/return", items:, **attributes
    )
  end

  def charged_payment(merchant = create_merchant, card: plain_card(merchant), **)
    open_payment(merchant, **).tap { |payment| payment.charge_directly(card) }
  end

  def plain_card(merchant)
    merchant.adapter.test_cards.find { |card| card.plain? && !card.debit? }
  end
end
