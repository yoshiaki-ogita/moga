require "rails_helper"

RSpec.describe "家族が見るだけの入口", type: :request do
  let(:owner) { create(:user, name: "おぎでん", password: "password123") }
  let(:family_password) { "kazoku-otoshidama" }

  def log_in_owner
    post login_path, params: { email: owner.email, password: "password123" }
  end

  def open_entrance
    owner.open_family_view(family_password, family_password)
    owner.reload
  end

  def enter_as_family(password = family_password)
    post family_entrance_path(owner.family_view_token), params: { family_password: password }
  end

  describe "持ち主の設定の画面" do
    it "Home に「家族が見るだけの入口」への道がある" do
      log_in_owner
      get home_path
      expect(response.body).to include("家族が見るだけの入口", family_view_path)
    end

    it "初めは入口が閉じている" do
      log_in_owner
      get family_view_path
      expect(response.body).to include("今は、入口が閉じています")
    end

    it "家族用パスワードを決めると、家族用の住所ができる" do
      log_in_owner
      patch family_view_path, params: { family_password: family_password, family_password_confirmation: family_password }
      expect(response).to redirect_to(family_view_path)
      owner.reload
      expect(owner.family_view_open?).to be true
      follow_redirect!
      expect(response.body).to include("今は、入口が開いています", "/family/#{owner.family_view_token}")
    end

    it "独自ドメインがあれば、住所はそちらで出す" do
      allow(ENV).to receive(:fetch).and_call_original
      allow(ENV).to receive(:fetch).with("APP_HOSTS", "").and_return("moga-2qx4.onrender.com,moga.ogiden-jp.com")
      log_in_owner
      open_entrance
      get family_view_path
      expect(response.body).to include("https://moga.ogiden-jp.com/family/#{owner.family_view_token}")
    end

    it "短すぎる・確認と違う家族用パスワードは決められない" do
      log_in_owner
      patch family_view_path, params: { family_password: "short", family_password_confirmation: "short" }
      expect(response).to have_http_status(:unprocessable_content)
      patch family_view_path, params: { family_password: family_password, family_password_confirmation: "chigau-mojiretsu" }
      expect(response).to have_http_status(:unprocessable_content)
      expect(owner.reload.family_view_open?).to be false
    end

    it "家族用パスワードを変えても、住所は変わらない" do
      log_in_owner
      open_entrance
      token = owner.family_view_token
      patch family_view_path, params: { family_password: "atarashii-kazoku", family_password_confirmation: "atarashii-kazoku" }
      expect(owner.reload.family_view_token).to eq token
    end

    it "家族用パスワードは、元の文字のまま保存しない" do
      open_entrance
      expect(owner.family_password_digest).not_to include(family_password)
    end

    it "ログインしていない人は開けない" do
      get family_view_path
      expect(response).to redirect_to(root_path)
    end

    it "お試しの人は開けない" do
      post demo_session_path
      get family_view_path
      expect(response).to redirect_to(home_path)
    end
  end

  describe "家族の入口" do
    before { open_entrance }

    it "家族用の住所を開くと、持ち主の名前と家族用パスワードの欄が出る" do
      get family_entrance_path(owner.family_view_token)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("家族の入口", "おぎでん", "MOGA の家族用パスワード")
    end

    it "正しい家族用パスワードで、持ち主の Home が見るだけで開く" do
      owner.phases.find_by(code: "A").update!(name: "特定社労士")
      enter_as_family
      expect(response).to redirect_to(home_path)
      follow_redirect!
      expect(response.body).to include("おぎでん の MOGA を、家族として見ています（見るだけ）。", "特定社労士")
    end

    it "わたしの轍も読める" do
      owner.diaries.create!(diary_on: Date.current, word: "今日も一歩")
      enter_as_family
      get diary_path(Date.current)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("今日も一歩")
    end

    it "違う家族用パスワードでは入れない" do
      enter_as_family("machigai-desu")
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("MOGA の家族用パスワードが違います")
      get home_path
      expect(response).to redirect_to(root_path)
    end

    it "MOGA のパスワードでは家族の入口に入れない" do
      enter_as_family("password123")
      expect(response).to have_http_status(:unprocessable_content)
    end

    it "家族用パスワードを何度も試すと、しばらく入れなくなる" do
      10.times { enter_as_family("machigai-desu") }
      enter_as_family
      expect(response).to have_http_status(:too_many_requests)
      expect(response.body).to include("試みが多すぎます")
    end

    it "住所が違うと入れない" do
      get family_entrance_path("dareka-no-detarame")
      expect(response).to redirect_to(root_path)
    end

    it "家族は書き込めない（大窓の名前も、轍も変わらない）" do
      enter_as_family
      phase = owner.phases.find_by(code: "A")
      patch phase_path(phase), params: { phase: { name: "いたずら" } }
      expect(response).to have_http_status(:see_other)
      expect(phase.reload.name).not_to eq "いたずら"
      follow_redirect!
      expect(response.body).to include("家族の入口は見るだけです。")

      patch diary_path(Date.current), params: { diary: { word: "書き換え" } }
      expect(owner.diaries.find_by(diary_on: Date.current)&.word).not_to eq "書き換え"
    end

    it "家族には、パスワードを変える画面・二段階認証・家族の入口の設定を出さず、開かせない" do
      enter_as_family
      get home_path
      expect(response.body).not_to include(edit_password_path, two_factor_path, family_view_path)
      [ edit_password_path, two_factor_path, family_view_path ].each do |path|
        get path
        expect(response).to redirect_to(home_path)
      end
    end

    it "家族として入っている時に、同じ住所でもう一度「開く」を押しても入り直せる" do
      enter_as_family
      get family_entrance_path(owner.family_view_token)
      enter_as_family
      expect(response).to redirect_to(home_path)
      follow_redirect!
      expect(response.body).to include("ようこそ。おぎでん の MOGA です（見るだけ）")
    end

    it "お試し中の人も、家族の入口から入れる" do
      post demo_session_path
      enter_as_family
      expect(response).to redirect_to(home_path)
      follow_redirect!
      expect(response.body).to include("おぎでん の MOGA を、家族として見ています（見るだけ）。")
    end

    it "家族もログアウトはできる" do
      enter_as_family
      delete logout_path
      expect(response).to redirect_to(root_path)
      get home_path
      expect(response).to redirect_to(root_path)
    end

    it "持ち主が入口を閉じると、入っていた家族も外に出され、住所も使えなくなる" do
      token = owner.family_view_token
      enter_as_family
      owner.close_family_view
      get home_path
      expect(response).to redirect_to(root_path)
      get family_entrance_path(token)
      expect(response).to redirect_to(root_path)
    end

    it "持ち主が家族用パスワードを変えると、入っていた家族は入り直しになる" do
      enter_as_family
      owner.open_family_view("atarashii-kazoku", "atarashii-kazoku")
      get home_path
      expect(response).to redirect_to(root_path)
      enter_as_family("atarashii-kazoku")
      expect(response).to redirect_to(home_path)
    end

    it "持ち主本人は、家族とは別に今までどおり書き込める" do
      log_in_owner
      phase = owner.phases.find_by(code: "A")
      patch phase_path(phase), params: { phase: { name: "社労士" } }
      expect(phase.reload.name).to eq "社労士"
    end
  end
end
