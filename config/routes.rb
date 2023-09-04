# frozen_string_literal: true

Rails.application.routes.draw do
  resources :listings

  resources :categories, param: :name, only: [] do
    resources :listings
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  root 'home#index'
  # match '*path' => 'application#index', via: %i[get post put patch delete]
end
