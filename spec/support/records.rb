module Records
  SHOP_URL = "http://shop.test/notifications"

  def create_merchant(gateway = "iyzico", **attributes)
    Merchant.create!(name: "Test shop", gateway:, notification_url: SHOP_URL, **attributes)
  end
end
