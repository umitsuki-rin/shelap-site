Rails.application.routes.draw do
  root "home#index"

  resources :songs, only: %i[index show]
  resources :news, only: %i[index show]
  resources :contacts, only: :create
  get "privacy", to: "pages#privacy"

  resource :session, path: "admin/session", only: %i[new create destroy]

  namespace :admin do
    root "dashboard#show"
    resource :site_setting, only: %i[show edit update]
    resource :profile, only: %i[show edit update]
    resource :price_list, only: %i[show edit update] do
      post :preview
    end
    resources :songs, except: :show
    resources :news, except: :show
    resources :contacts, only: %i[index show update destroy]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
