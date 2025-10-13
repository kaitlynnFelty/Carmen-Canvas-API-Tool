Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest

  # Route for fetching course numbers
  get '/course_number', to: 'courses#course_number'

  # Route for fetching course titles
  get '/title', to: 'courses#title'

  # Route for fetching all courses (numbers and titles combined)
  get '/all_courses', to: 'courses#all_courses'

  # Route for rendering the course_info HTML page
  get '/course_info', to: 'courses#course_info'

  # Defines the root path route ("/")
  root "courses#course_info"
end
