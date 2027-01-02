RSpec.describe "Races around a payment" do
  let(:merchant) { create_merchant }

  it "takes one card for a payment" do
    %i[ begin_authentication charge_directly ].each do |step|
      payment = open_payment(merchant)
      results = race(3, over: payment) { Payment.find(payment.id).public_send(step, plain_card(merchant)) }

      expect(results.grep(Payment::Stateful::InvalidTransition).size).to eq(2), step.to_s
      expect(payment.events.where(kind: "card_submitted").count).to eq(1), step.to_s
    end
  end

  it "takes one of several codes that are sent at the same moment" do
    payment = open_payment(merchant)
    payment.begin_authentication(plain_card(merchant))
    results = race(8, over: payment) { Payment.find(payment.id).complete_authentication(merchant.adapter.otp) }

    expect(results.grep(Payment::Stateful::InvalidTransition).size).to eq(7)
    expect(payment.reload).to be_captured
  end

  it "accepts a PayTR order number once" do
    paytr = create_merchant("paytr")
    results = race(6) { open_payment(paytr, reference: "SAME") }

    expect(results.grep(Payment).size).to eq(1)
    expect(results.grep(ActiveRecord::RecordNotUnique).size).to eq(5)
  end
end
