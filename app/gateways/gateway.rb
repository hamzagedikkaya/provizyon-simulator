# What the simulator needs to know about a payment gateway besides its HTTP API.
class Gateway
  ADAPTERS = { "iyzico" => "Iyzico::Gateway", "paytr" => "Paytr::Gateway" }.freeze

  class << self
    def for(key) = ADAPTERS.fetch(key).constantize.new
    def keys = ADAPTERS.keys
  end

  def key = raise(NotImplementedError)
  def flows = raise(NotImplementedError)
  def generate_credentials = raise(NotImplementedError)
  def failure_message(code, locale) = raise(NotImplementedError)
  def authentication_failure_code = raise(NotImplementedError)
  def decline_codes = raise(NotImplementedError)

  # Flows whose customers pay on the page of the simulator.
  def hosted_flows = flows

  def otp = catalog.fetch(:otp)
  def test_cards = @test_cards ||= catalog.fetch(:test_cards).map { |card| TestCard.new(**card) }
  def find_test_card(number) = test_cards.find { |card| card.number == number.to_s.gsub(/\s/, "") }
  def catalog = @catalog ||= Rails.application.config_for("gateways/#{key}")
end
