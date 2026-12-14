require "sidekiq/web"
require "sidekiq/cron/web"

Rails.application.routes.draw do
  # Sidekiq dashboard (development only - add authentication before exposing it elsewhere)
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  resources :books, only: %i[index show create destroy], module: "books/controllers"

  scope module: "borrowings/controllers" do
    resources :borrowings, only: :create do
      resource :return, only: :create
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
