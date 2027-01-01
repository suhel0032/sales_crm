Rails.application.routes.draw do
  root "dashboard#index"

  get "dashboard", to: "dashboard#index"

  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  resources :users

  resources :leads do
    resources :follow_ups, except: [:index, :show]
  end
  get "follow-ups", to: "follow_ups#index", as: :follow_ups
  get "pipeline", to: "leads#pipeline"
  

  patch "follow-ups/:id/complete",
      to: "follow_ups#complete",
      as: :complete_follow_up

  patch "follow-ups/:id/missed",
      to: "follow_ups#missed",
      as: :miss_follow_up

  patch "leads/:id/update_status",
      to: "leads#update_status",
      as: :update_lead_status   
  get "callbacks", to: "follow_ups#callbacks", as: :callbacks 
end


