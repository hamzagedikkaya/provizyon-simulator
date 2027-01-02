class Iyzico::Gateway < Gateway
  EVENTS = { "checkout_form" => "CHECKOUT_FORM_AUTH", "non_3ds" => "API_AUTH", "three_ds" => "THREE_DS_AUTH" }.freeze

  def key = "iyzico"
  def flows = EVENTS.keys
  def hosted_flows = %w[ checkout_form ]

  def generate_credentials
    api_key = "sandbox-#{SecureRandom.alphanumeric(32)}"
    [ api_key, { api_key:, secret_key: "sandbox-#{SecureRandom.alphanumeric(32)}", merchant_id: SecureRandom.random_number(3_000_000..3_999_999) } ]
  end

  def authentication_failure_code = "UNKNOWN"
  def decline_codes = catalog[:bank_errors].keys.map(&:to_s)
  def failure_message(code, locale) = Iyzico::Error.bank(code).message_in(locale)
end
