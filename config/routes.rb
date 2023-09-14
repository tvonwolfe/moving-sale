# frozen_string_literal: true

Rails.application.routes.draw do
  namespace :admin do
    get :login, to: 'auth#show'
    post :login, to: 'auth#login'
    get :logout, to: 'auth#logout'
  end

  resources :listings do
    member do
      post :publish
      post :unpublish

      post :sold
      post :re_list
    end
  end

  resources :categories, param: :name, only: [] do
    resources :listings
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  root 'home#index'
  # match '*path' => 'application#index', via: %i[get post put patch delete]
end
