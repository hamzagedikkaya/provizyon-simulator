RSpec.describe Merchant do
  it "generates credentials in the shape each gateway uses" do
    expect(create_merchant("iyzico").credentials).to include("api_key" => /\Asandbox-\w{32}\z/, "secret_key" => /\Asandbox-\w{32}\z/)
    expect(create_merchant("paytr").credentials).to include("merchant_id" => /\A\d{6}\z/, "merchant_key" => /\A\w{16}\z/, "merchant_salt" => /\A\w{16}\z/)
  end

  it "accepts only http and https addresses" do
    urls = { "http://localhost:4000/x" => true, "https://shop.test" => true, "ftp://shop.test" => false, "javascript:alert(1)" => false, "shop" => false, "http://" => false }

    expect(urls.keys.map { |url| described_class.new(name: "S", gateway: "iyzico", notification_url: url).valid? }).to eq(urls.values)
  end
end
