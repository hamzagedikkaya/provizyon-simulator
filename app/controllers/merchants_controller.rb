class MerchantsController < ApplicationController
  before_action :find_merchant, only: %i[ show edit update ]

  def index
    @merchants = Merchant.order(:name, :id)
  end

  def new
    @merchant = Merchant.new(gateway: Gateway.keys.first)
  end

  def create
    @merchant = Merchant.new(merchant_params.merge(gateway: params.dig(:merchant, :gateway).to_s))
    return render(:new, status: :unprocessable_content) unless @merchant.save

    redirect_to @merchant, notice: t(".created")
  end

  def update
    return render(:edit, status: :unprocessable_content) unless @merchant.update(merchant_params)

    redirect_to @merchant, notice: t(".updated")
  end

  private
    def find_merchant
      @merchant = Merchant.find(params[:id])
    end

    def merchant_params
      params.expect(merchant: %i[ name notification_url ])
    end
end
