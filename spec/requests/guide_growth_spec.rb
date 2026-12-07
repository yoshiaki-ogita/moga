require "rails_helper"

RSpec.describe "使い方の画面の「成長する記録」", type: :request do
  it "ログインしていなくても、作者の言葉と4つの機能が読める（振り返りへの道は出さない）" do
    get guide_path
    expect(response.body).to include("成長する記録", "客観的に自分を数値化し", "1年前の今日", "総括")
    expect(response.body).not_to include(reviews_path)
  end

  it "ログインしていれば、振り返りと総括の置き場へ行ける" do
    user = create(:user, password: "password123")
    post login_path, params: { email: user.email, password: "password123" }
    get guide_path
    expect(response.body).to include(reviews_path, summaries_path)
  end
end
