# What the simulator needs to know about a payment gateway besides its HTTP API.
class Gateway
  ADAPTERS = { "iyzico" => "Iyzico::Gateway", "paytr" => "Paytr::Gateway" }.freeze

  class << self
    def for(key) = ADAPTERS.fetch(key).constantize.new
    def keys = ADAPTERS.keys
  end

  def key = raise(NotImplementedError)
  def generate_credentials = raise(NotImplementedError)
end
