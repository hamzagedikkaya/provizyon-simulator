class PaymentEvent < ApplicationRecord
  belongs_to :payment, inverse_of: :events
  belongs_to :subject, polymorphic: true, optional: true
end
