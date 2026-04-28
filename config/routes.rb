Rails.application.routes.draw do
  root "matches#index"

  get  "login",  to: "sessions#new",     as: :login
  post "login",  to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  get  "signup", to: "registrations#new",    as: :signup
  post "signup", to: "registrations#create"

  resources :matches, only: [ :index, :new, :create, :show ] do
    member do
      post :resign
      post :offer_draw
      post :accept_draw
      post :decline_draw
    end
    resources :moves, only: [ :create ]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
