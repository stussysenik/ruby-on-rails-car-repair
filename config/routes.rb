Rails.application.routes.draw do
  root "cars#index"

  resources :cars, only: [:index, :show], param: :id

  get "database", to: "database#index", as: :database
  get "analytics", to: "analytics#index", as: :analytics
  get "marketplace", to: "marketplace#index", as: :marketplace
  get "garage", to: "garage#index", as: :garage
  get "activity", to: "activity#index", as: :activity

  get "methodology", to: "pages#methodology", as: :methodology
  get "faq", to: "pages#faq", as: :faq
  get "terms", to: "pages#terms", as: :terms
  get "privacy", to: "pages#privacy", as: :privacy
end
