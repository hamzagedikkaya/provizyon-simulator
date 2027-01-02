class Paytr::Gateway < Gateway
  DECLINED = "0"
  AUTHENTICATION_FAILED = "2"

  def key = "paytr"
  def flows = %w[ iframe ]

  def generate_credentials
    merchant_id = SecureRandom.random_number(100_000..999_999).to_s
    [ merchant_id, { merchant_id:, merchant_key: SecureRandom.alphanumeric(16), merchant_salt: SecureRandom.alphanumeric(16) } ]
  end

  def authentication_failure_code = AUTHENTICATION_FAILED
  def decline_codes = [ DECLINED ]
  def failure_message(code, locale) = catalog[:failure_reasons].fetch(code.to_i).fetch(locale.to_sym)
end
