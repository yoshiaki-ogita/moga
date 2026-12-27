Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "static_pages#top"

  # 使い方の画面（#115）。ログインしていなくても読める
  get "guide", to: "static_pages#guide", as: :guide
  get "two_factor_notice", to: "static_pages#two_factor_notice", as: :two_factor_notice
  # 利用規約とプライバシーポリシー（暫定版、2026-12-27 制定）
  get "terms", to: "static_pages#terms", as: :terms
  get "privacy", to: "static_pages#privacy", as: :privacy

  # ユーザー登録（S2）
  resources :users, only: %i[new create]

  # ログイン（S3）・ログアウト
  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout
  # パスワードを変える（ログインしている本人だけ）
  resource :password, only: %i[edit update]
  # 二段階認証（守り2）：使うかどうかは本人が選ぶ。設定と、予備の鍵16個
  resource :two_factor, only: %i[show new create destroy]
  # ログインの2段目：パスワードのあと、アプリの6桁（または予備の鍵）を入れる
  resource :two_factor_login, only: %i[new create]
  # 「お試しで見る」：登録なしで見本の曼荼羅を見る（見るだけ）
  post "demo", to: "demo_sessions#create", as: :demo_session

  # 家族が見るだけの入口（2026-12-28）
  #   持ち主の設定：MOGA の家族用パスワードを決める・入口を閉じる
  resource :family_view, only: %i[show update destroy]
  #   家族の入口：家族用の住所を開き、家族用パスワードを入れて入る
  get "family/:token", to: "family_sessions#new", as: :family_entrance
  post "family/:token", to: "family_sessions#create"

  # ログイン後のHome（曼荼羅）
  get "home", to: "home#index", as: :home

  # わたしの轍（真ん中の丸から開く毎日の日誌）。日付で開く（例：/diaries/2026-11-17）
  resources :diaries, only: %i[index show update], param: :date
  # 振り返り（成長する記録 段2）：週・月・四半期・半年・1年。日付は期間の始まりの日（例：/reviews/month/2026-12-01）
  get "reviews", to: "reviews#index", as: :reviews
  constraints kind: /week|month|quarter|half|year/ do
    get "reviews/:kind/:date", to: "reviews#show", as: :review
    patch "reviews/:kind/:date", to: "reviews#update"
  end
  # この期間の記録を書き出す（成長する記録 段3）：?from=YYYY-MM-DD&to=YYYY-MM-DD
  get "record_export", to: "record_exports#show", as: :record_export
  # 総括の置き場（成長する記録 段4）：大窓Fにも並ぶ。消すボタンは置かない
  resources :summaries, only: %i[index new create edit update]
  # △ できなかった予定を、明日の轍へ写す（#123）
  post "diary_plans/:id/carry", to: "diary_plans#carry", as: :carry_diary_plan

  # 大窓の画面と、名前の編集（#13）
  resources :phases, only: %i[show edit update] do
    # 小窓（窓 1〜8）の作成（#14）・詳細（#16）・編集（#17）・削除（#18）
    resources :windows, only: %i[new create show edit update destroy], shallow: true do
      # 課題の作成（#19）・編集（#21）・削除（#22）・「済み」と「まだに戻す」（#23）
      resources :plans, only: %i[create edit update destroy] do
        member do
          patch :done
          patch :undone
        end
      end
      # 記録の作成（#24）・編集（#26）・削除（#27）
      resources :entries, only: %i[create edit update destroy]
    end
  end
end
