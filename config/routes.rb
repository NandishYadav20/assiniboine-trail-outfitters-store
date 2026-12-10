Rails.application.routes.draw do
  devise_for :users

  root "pages#home"
  get "about", to: "pages#about", as: :about
  get "contact", to: "pages#contact", as: :contact

  resources :products, only: %i[index show] do
    collection { get :search }
  end
  resources :categories, only: :show

  get "cart", to: "cart#show", as: :cart
  post "cart/items", to: "cart#add", as: :cart_items
  patch "cart/items/:product_id", to: "cart#update_item", as: :cart_item
  delete "cart/items/:product_id", to: "cart#remove_item", as: nil

  get "checkout", to: "checkout#new", as: :new_checkout
  post "checkout", to: "checkout#create", as: :checkout
  get "checkout/success", to: "checkout#success", as: :checkout_success
  get "checkout/cancel", to: "checkout#cancel", as: :checkout_cancel
  get "orders", to: "orders#index", as: :orders
  get "orders/:order_number", to: "checkout#confirmation", as: :order_confirmation

  post "webhooks/stripe", to: "webhooks#stripe", as: :stripe_webhook

  get "account", to: "accounts#edit", as: :account
  patch "account", to: "accounts#update"

  namespace :admin do
    resource :session, only: %i[new create destroy], path: "login"
    get "logout", to: "sessions#destroy", as: :admin_logout
    resources :products, except: :show
    resources :categories, except: :show
    resources :orders, only: %i[index show update]
    resources :provinces, only: %i[index edit update]
    resources :pages, only: %i[index edit update]
  end
end