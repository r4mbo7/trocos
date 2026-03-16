Rails.application.routes.draw do
  resource :session
  resource :registration, only: [ :new, :create ]
  resource :profile, only: [ :edit, :update, :destroy ]
  resources :passwords, param: :token

  # OAuth callbacks
  get "auth/:provider/callback", to: "oauth_callbacks#create"
  get "auth/failure", to: "oauth_callbacks#failure"
  resources :listings, except: :show do
    patch :toggle, on: :member
    resources :interests, only: [ :new, :create ]
  end

  resources :interests, only: [] do
    patch :withdraw, on: :member
    patch :dismiss, on: :member
  end
  get "my-listings", to: "listings#my_listings", as: :my_listings

  resources :members, only: [ :index, :show ]

  resources :exchanges, only: [ :index, :new, :create ] do
    patch :confirm, on: :member
    patch :cancel, on: :member
  end

  namespace :admin do
    resource :dashboard, only: :show, controller: "dashboard"
    resources :categories
    resources :exchanges, only: :index
    resources :members, only: :index do
      patch :deactivate, on: :member
      patch :reactivate, on: :member
    end
    resource :settings, only: [ :edit, :update ]
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  get "manifesto/:locale", to: "manifesto#show", as: :manifesto, constraints: { locale: /en|fr/ }

  root "dashboard#show"
end
