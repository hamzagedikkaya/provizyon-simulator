class Merchant < ApplicationRecord
  has_many :payments, dependent: :restrict_with_error

  validates :name, presence: true, length: { maximum: 80 }
  validates :gateway, inclusion: { in: ->(_) { Gateway.keys } }
  validates :notification_url, presence: true
  validates :notification_url, http_url: true, allow_blank: true

  normalizes :notification_url, with: ->(url) { url.strip.presence }

  before_validation :generate_credentials, on: :create

  def adapter
    @adapter ||= Gateway.for(gateway)
  end

  private
    def generate_credentials
      return if identifier.present? || Gateway.keys.exclude?(gateway)

      self.identifier, self.credentials = adapter.generate_credentials
    end
end
