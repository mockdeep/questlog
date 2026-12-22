# frozen_string_literal: true

Rails.application.routes.draw do
  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html

  get "manifest", to: "rails/pwa#manifest", as: :pwa_manifest, defaults: { format: :json }
  get "service-worker", to: "rails/pwa#service_worker", as: :pwa_service_worker

  scope defaults: { format: :html }, format: false do
    root "pages#index"

    resource :session, only: [:new, :create, :destroy]
    resource :push_subscription, only: [:create, :destroy] do
      post :sync
    end
    resource :account, only: [:show, :remove, :destroy]

    resource :bulk_task, only: [:new, :create]
    resources :free_accounts, only: [:new, :create]
    resources :charges, only: [:new, :create]
    resources :root_tasks, only: [:index]
    resources :leaf_tasks, only: [:index]
    resources :tree_tasks, only: [:index]
    resources :tags, only: [:index, :show, :edit, :update]
    resources :tasks, only: [:index, :create, :show, :update, :destroy]
    resources :timeframes, only: [:index]
    resources :alpha, only: [:index]
    resources :help, only: [:index]
    get "/what", to: "pages#what"
    get "/privacy", to: "pages#privacy"
  end

  constraints AdminConstraint.new do
    mount MissionControl::Jobs::Engine, at: "jobs"
  end
end
