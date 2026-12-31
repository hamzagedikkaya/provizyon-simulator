class MerchantsController < ApplicationController
  def index
    @merchants = Merchant.order(:name, :id)
  end
end
