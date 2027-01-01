# Codes and messages come from config/gateways/iyzico.yml. A hint names the exact field when the
# documented message is too general to act on.
class Iyzico::Error < StandardError
  attr_reader :code, :group, :hint, :details

  def self.bank(group, **options)
    new(catalog[:bank_errors].fetch(group.to_sym)[:code], group:, **options)
  end

  def self.catalog = @catalog ||= Iyzico::Gateway.new.catalog

  def initialize(code, group: nil, hint: nil, **details)
    @code, @group, @hint, @details = code, group, hint, details
    super([ code, hint ].compact.join(": "))
  end

  def message_in(locale)
    texts = group ? self.class.catalog[:bank_errors].fetch(group.to_sym) : self.class.catalog[:errors][code]
    texts ? texts[locale.to_sym] || texts[:en] : hint
  end
end
