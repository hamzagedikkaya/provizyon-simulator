class Iyzico::Gateway < Gateway
  def key = "iyzico"

  def generate_credentials
    api_key = "sandbox-#{SecureRandom.alphanumeric(32)}"
    [ api_key, { api_key:, secret_key: "sandbox-#{SecureRandom.alphanumeric(32)}", merchant_id: SecureRandom.random_number(3_000_000..3_999_999) } ]
  end
end
