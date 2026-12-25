require "rails_helper"

# 利用規約（暫定版）とプライバシーポリシー（暫定版）（2026-12-25 作者の決定、12-27 制定）
RSpec.describe "利用規約とプライバシーポリシー", type: :request do
  it "ログインしていなくても利用規約が読める" do
    get terms_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("利用規約（暫定版）", "公序良俗", "限定公開", "30日前", "故意または重大な過失")
  end

  it "ログインしていなくてもプライバシーポリシーが読める" do
    get privacy_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("プライバシーポリシー（暫定版）", "公序良俗", "14日以内", "AI の学習", "Sentry")
  end

  it "どの画面の下にも、2つへのリンクがある" do
    get root_path
    expect(response.body).to include('class="site-footer"')
    expect(response.body).to include(%(href="#{terms_path}"), %(href="#{privacy_path}"))
  end

  it "本名の漢字は出ない（作者名はおぎでん）" do
    get terms_path
    expect(response.body).to include("おぎでん")
    expect(response.body).not_to include("荻田")
  end
end
