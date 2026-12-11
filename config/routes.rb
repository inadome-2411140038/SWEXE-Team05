Rails.application.routes.draw do
  root "home#index"

  resources :spots, only: [:index, :show] do
    resources :reviews, only: [:new, :create] do
      collection do
        post :confirm
        post :edit
        get :completed
      end
    end
  end

  get "recommendations", to: "recommendations#index", as: :recommendations

  get "switch_locale/:locale", to: "application#switch_locale", as: :switch_locale

  # 管理者ログイン・ログアウト
  get "admin/login", to: "admin#login", as: :admin_login
  post "admin/login", to: "admin#authenticate", as: :admin_authenticate
  delete "admin/logout", to: "admin#logout", as: :admin_logout

  get "admin/index", to: "admin#index", as: :admin_index
  get "admin/spots", to: "admin#spots", as: :admin_spots
  get "admin/reviews", to: "admin#reviews", as: :admin_reviews

  get "admin/review_statistics", to: "admin#review_statistics", as: :admin_review_statistics

  get "admin/new", to: "admin#new", as: :admin_new
  post "admin/create", to: "admin#create", as: :admin_create

  get "admin/edit/:id", to: "admin#edit", as: :admin_edit
  patch "admin/update/:id", to: "admin#update", as: :admin_update

  get "admin/delete/:id", to: "admin#delete", as: :admin_delete
  delete "admin/destroy/:id", to: "admin#destroy", as: :admin_destroy

  delete "admin/delete_image/:id", to: "admin#delete_image", as: :admin_delete_image

  delete "admin/delete_sub_image/:id/:image_id",
         to: "admin#delete_sub_image",
         as: :admin_delete_sub_image

  get "admin/delete_review/:id", to: "admin#delete_review", as: :admin_delete_review
  delete "admin/destroy_review/:id", to: "admin#destroy_review", as: :admin_destroy_review

  get "up" => "rails/health#show", as: :rails_health_check
end