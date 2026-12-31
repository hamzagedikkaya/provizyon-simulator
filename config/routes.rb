Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "merchants#index"

  resources :merchants, except: :destroy, path: "shops"
  resource :preferences, only: :update
end
