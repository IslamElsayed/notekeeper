Rails.application.routes.draw do
  devise_for :users

  resources :notes do
    resources :note_users, only: %i[create destroy]
  end
  resources :tags, only: :create

  get "up" => "rails/health#show", as: :rails_health_check

  root "notes#index"
end
