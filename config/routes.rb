Rails.application.routes.draw do
  devise_for :users

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  resources :profiles, only: :index do
    resources :contact_requests, only: %i[new create]
  end
  resource :my_profile, only: %i[edit update]
  resources :contact_requests, only: [] do
    collection do
      get :received
    end

    member do
      patch :approve
    end
  end

  authenticated :user do
    root "profiles#index", as: :authenticated_root
  end

  unauthenticated do
    root "home#show", as: :unauthenticated_root
  end
end
