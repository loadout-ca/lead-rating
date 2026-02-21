LeadRating::Engine.routes.draw do
  resources :leads do
    member do
      post :rate
      post :archive
      post :unarchive
    end
  end

  root "leads#index"
end
