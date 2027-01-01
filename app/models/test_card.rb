TestCard = Data.define(:number, :association, :type, :bank, :failure, :md_status, :three_ds_available, :refundable, :foreign) do
  def initialize(
    number:, association:, type:, bank: nil, failure: nil, md_status: 1, three_ds_available: true, refundable: true, foreign: false
  )
    super
  end

  def bin = number.first(6)
  def last_four = number.last(4)
  def approved? = failure.nil?

  def debit? = type == "DEBIT_CARD"
  def cvc_length = association == "AMERICAN_EXPRESS" ? 4 : 3
  def cvc = "1" * cvc_length

  # Behaves like an ordinary card from start to finish: no decline, no special 3D Secure or refund behaviour.
  def plain? = approved? && md_status == 1 && three_ds_available && refundable
end
