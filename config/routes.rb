Rails.application.routes.draw do
  resources :listings

  resources :categories do
    resources :listings
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
end
