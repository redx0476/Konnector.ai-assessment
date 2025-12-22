Rails.application.routes.draw do
  devise_for :users

  # Root path
  root "dashboard#index"

  # Dashboard
  get "dashboard", to: "dashboard#index"

  # Schools and nested courses
  resources :schools do
    resources :courses, only: [ :new, :create ], shallow: true
  end

  # Courses and nested batches
  resources :courses, only: [ :index, :show, :edit, :update, :destroy ] do
    resources :batches, only: [ :new, :create ], shallow: true
  end

  # Batches
  resources :batches, only: [ :index, :show, :edit, :update, :destroy ] do
    resources :enrollments, only: [ :create ]
    member do
      get :students
    end
  end

  # Enrollments
  resources :enrollments, only: [ :index, :show ] do
    member do
      patch :approve
      patch :deny
      patch :update_progress
    end
  end

  # Admin routes
  namespace :admin do
    resources :users, only: [ :index, :new, :create, :edit, :update, :destroy ]
  end

  # API routes
  namespace :api do
    namespace :v1 do
      resources :schools, only: [ :index, :show, :create, :update ]

      resources :courses, only: [ :index, :show, :create, :update ]

      resources :batches, only: [ :index, :show, :create, :update ] do
        member do
          get :students
        end
      end

      resources :enrollments, only: [ :index, :show, :create ] do
        member do
          patch :approve
          patch :deny
          patch :update_progress
        end
      end
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
