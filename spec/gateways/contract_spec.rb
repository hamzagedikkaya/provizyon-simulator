# Everything the simulator expects from a gateway, so a third one cannot forget a part.
RSpec.describe Gateway, type: :request do
  described_class.keys.each do |key|
    describe key do
      let(:merchant) { create_merchant(key) }

      it "is explained on the page of a shop" do
        I18n.available_locales.each do |locale|
          cookies[:provizyon_locale] = locale
          get merchant_path(merchant)
          expect(response).to have_http_status(:ok)
        end
      end
    end
  end
end
