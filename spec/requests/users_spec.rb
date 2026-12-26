require "rails_helper"

RSpec.describe "Users（ユーザー登録）", type: :request do
  describe "GET /users/new" do
    it "登録画面が表示される" do
      get new_user_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ユーザー登録")
    end

    it "パスワードの欄に長い合言葉のお勧めが出る（守り6）" do
      get new_user_path
      expect(response.body).to include("16文字ほどの長い合言葉がお勧めです", "ほかの場所と同じパスワードは使わないでください")
    end

    it "限定公開のお知らせと、利用規約・プライバシーポリシーへの同意の印が出る" do
      get new_user_path
      expect(response.body).to include("今の MOGA は限定公開です")
      expect(response.body).to include('name="user[terms_agreement]"')
      expect(response.body).to include(terms_path, privacy_path)
    end
  end

  describe "POST /users" do
    let(:valid_params) do
      { user: { name: "moga太郎", email: "taro@example.com",
                password: "password123", password_confirmation: "password123",
                terms_agreement: "1" } }
    end

    it "正しく入力すると登録され、ログイン状態で Home へ進む" do
      expect { post users_path, params: valid_params }.to change(User, :count).by(1)
      expect(response).to redirect_to(home_path)
      follow_redirect!
      expect(response.body).to include("moga太郎").and include("大窓A")
    end

    it "同じメールアドレスでは登録できない" do
      create(:user, email: "taro@example.com")
      expect { post users_path, params: valid_params }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("メールアドレスは使用できません")
      expect(response.body).not_to include("すでに使われています")
    end

    it "名前が空だと登録できない" do
      valid_params[:user][:name] = ""
      expect { post users_path, params: valid_params }.not_to change(User, :count)
      expect(response.body).to include("名前を入力してください")
    end

    it "注意を受けた欄も箱（field_with_errors）で包まれず、他の欄と同じ幅のまま（#107）" do
      valid_params[:user][:name] = ""
      post users_path, params: valid_params
      expect(response.body).to include("名前を入力してください")
      expect(response.body).not_to include("field_with_errors")
    end
  end

  describe "POST /users 同意の印（2026-12-26）" do
    let(:params) do
      { user: { name: "moga太郎", email: "taro@example.com",
                password: "password123", password_confirmation: "password123" } }
    end

    it "印がないと登録されず、同意を求める言葉が出る" do
      expect { post users_path, params: params }.not_to change(User, :count)
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("利用規約とプライバシーポリシーに同意してください")
    end

    it "印を外した（0）ままでも登録されない" do
      params[:user][:terms_agreement] = "0"
      expect { post users_path, params: params }.not_to change(User, :count)
    end
  end

  describe "POST /users 限定公開の名簿（2026-12-25 作者の決定）" do
    let(:params) do
      { user: { name: "moga太郎", email: "taro@example.com",
                password: "password123", password_confirmation: "password123",
                terms_agreement: "1" } }
    end

    around do |example|
      original = ENV.fetch(SignupAllowlist::ENV_KEY, nil)
      ENV[SignupAllowlist::ENV_KEY] = " Taro@Example.com , hanako@example.com"
      example.run
    ensure
      ENV[SignupAllowlist::ENV_KEY] = original
    end

    it "名簿にあるメールアドレス（大文字・空白ちがいも同じ）なら登録できる" do
      params[:user][:email] = "TARO@example.com"
      expect { post users_path, params: params }.to change(User, :count).by(1)
      expect(response).to redirect_to(home_path)
    end

    it "名簿にないメールアドレスは登録できず、限定公開とお試しで見るを伝える" do
      params[:user][:email] = "stranger@example.com"
      expect { post users_path, params: params }.not_to change(User, :count)
      expect(response).to have_http_status(:forbidden)
      expect(response.body).to include("まだ登録の名簿にありません", "お試しで見る")
    end

    it "名簿にない時は、そのアドレスがすでに登録済みかどうかを知らせない" do
      create(:user, email: "stranger@example.com")
      params[:user][:email] = "stranger@example.com"
      post users_path, params: params
      expect(response.body).not_to include("メールアドレスは使用できません")
    end
  end
end
