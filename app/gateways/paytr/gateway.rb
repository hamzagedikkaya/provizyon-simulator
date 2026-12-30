class Paytr::Gateway < Gateway
  def key = "paytr"

  def generate_credentials
    merchant_id = SecureRandom.random_number(100_000..999_999).to_s
    [ merchant_id, { merchant_id:, merchant_key: SecureRandom.alphanumeric(16), merchant_salt: SecureRandom.alphanumeric(16) } ]
  end
end
