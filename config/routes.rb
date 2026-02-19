Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Auth Route
      post "/login", to: "auth#login"

      # Resources
      resources :users
      resources :products
      resources :orders
    end
  end
end
