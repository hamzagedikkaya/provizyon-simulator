RSpec.describe Payment do
  let(:merchant) { create_merchant }

  describe "transitions" do
    it "charges a hosted payment once the customer enters the right code" do
      payment = open_payment(merchant)
      payment.begin_authentication(plain_card(merchant))
      payment.complete_authentication(merchant.adapter.otp)

      expect(payment).to have_attributes(state: "captured", md_status: 1, captured_at: be_present)
    end

    it "waits for the shop to charge an authenticated 3D Secure payment" do
      payment = open_payment(merchant, flow: "three_ds")
      payment.begin_authentication(plain_card(merchant))
      payment.complete_authentication(merchant.adapter.otp)

      expect(payment).to be_authenticated
      expect { payment.charge_authenticated }.to change { payment.reload.state }.to("captured")
    end

    it "remembers which test card was used" do
      merchant.adapter.test_cards.each do |card|
        expect(merchant.payments.build(card_bin: card.bin, card_last_four: card.last_four).test_card).to eq(card)
      end
    end

    it "keeps finished payments finished" do
      payment = open_payment(merchant)
      payment.charge_directly(merchant.adapter.test_cards.find(&:failure))

      expect(payment).to be_failed
      expect { payment.begin_authentication(plain_card(merchant)) }.to raise_error(Payment::Stateful::InvalidTransition)
    end

    it "records every step with the old and the new state" do
      steps = charged_payment(merchant).events.where(kind: "state_changed").map { |event| event.details.values_at("from", "to") }

      expect(steps).to eq([ %w[ pending captured ] ])
    end
  end

  it "shows no event before the payment itself" do
    payment = open_payment(merchant)

    expect(payment.record("api_called", at: 1.minute.ago).occurred_at).to eq(payment.created_at)
  end
end
