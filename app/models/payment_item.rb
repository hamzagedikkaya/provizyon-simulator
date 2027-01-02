class PaymentItem < ApplicationRecord
  belongs_to :payment, inverse_of: :items
end
