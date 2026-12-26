require "rails_helper"

# 新規登録の回数制限（本リリース前のコード点検、2026-12-03）
# 同じ相手からは1時間に5回まで。偽の利用者を大量に作られるのを入口で止める
RSpec.describe "新規登録の回数制限", type: :request do
  let(:limit) { UsersController::SIGNUP_LIMIT }

  def signup(index)
    post users_path, params: { user: { name: "moga太郎#{index}", email: "taro#{index}@example.com",
                                       password: "password123", password_confirmation: "password123",
                                       terms_agreement: "1" } }
  end

  it "5回までは今までどおり登録できる" do
    expect { limit.times { |i| signup(i) } }.to change(User, :count).by(limit)
  end

  it "6回目は断られ、利用者は増えない" do
    limit.times { |i| signup(i) }
    expect { signup(limit) }.not_to change(User, :count)
    expect(response).to have_http_status(:too_many_requests)
    expect(response.body).to include("登録の試みが多すぎます")
  end

  it "1時間たつと、また登録できる" do
    limit.times { |i| signup(i) }
    travel 1.hour + 1.second do
      expect { signup(limit) }.to change(User, :count).by(1)
    end
  end
end
