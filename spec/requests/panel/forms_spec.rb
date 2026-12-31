RSpec.describe "The forms of the panel" do
  let(:merchant) { create_merchant(name: "Flowers") }

  it "changes the addresses of a shop but never its gateway" do
    patch merchant_path(merchant), params: { merchant: { name: "Roses", notification_url: "http://shop.test/new", gateway: "paytr" } }

    expect(merchant.reload).to have_attributes(name: "Roses", notification_url: "http://shop.test/new", gateway: "iyzico")
  end

  it "keeps the shop when an address is wrong" do
    patch merchant_path(merchant), params: { merchant: { notification_url: "shop" } }

    expect(response).to have_http_status(:unprocessable_content)
    expect(merchant.reload.notification_url).to eq(Records::SHOP_URL)
  end
end
