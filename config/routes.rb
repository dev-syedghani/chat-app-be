Rails.application.routes.draw do
  post '/auth/register', to: 'auth#register'
  post '/auth/login',    to: 'auth#login'
  get  '/auth/me',       to: 'auth#me'

  resources :users, only: [:index]

  resources :channels, only: [:index, :create, :show] do
    member { post :join }
    resources :messages, only: [:index, :create]
  end

  resources :direct_conversations, only: [:index, :create, :show] do
    resources :messages, only: [:index, :create]
  end

  resources :notifications, only: [:index] do
    member { patch :mark_read }
    collection { post :mark_all_read }
  end

  mount ActionCable.server => '/cable'
end
