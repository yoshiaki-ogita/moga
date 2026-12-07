require "rails_helper"

RSpec.describe "振り返り（成長する記録 段2）", type: :request do
  let(:user) { create(:user, password: "password123") }

  before { travel_to Time.zone.local(2026, 12, 7, 9) }
  after { travel_back }

  it "ログインしていなければ開けない" do
    get reviews_path
    expect(response).to redirect_to(root_path)
  end

  context "ログインしている時" do
    before { post login_path, params: { email: user.email, password: "password123" } }

    it "轍の一覧から、週・月・四半期・半年・1年の振り返りへ行ける" do
      get diaries_path
      expect(response.body).to include(review_path("week", "2026-12-07"), review_path("month", "2026-12-01"),
                                       review_path("quarter", "2026-10-01"), review_path("half", "2026-07-01"),
                                       review_path("year", "2026-01-01"))
    end

    it "振り返りの入口に、作者の言葉と5つの期間が並ぶ" do
      get reviews_path
      expect(response.body).to include("客観的に自分を数値化し", "自らの手で創り上げていく事に他なりません！ユリイカ！",
                                       "2026年 第4四半期（10〜12月）", "2026年 下半期（7〜12月）")
    end

    it "期間の途中の日で開くと、始まりの日の住所へそろえる" do
      get review_path("month", "2026-12-15")
      expect(response).to redirect_to(review_path("month", "2026-12-01"))
    end

    it "前の期間・この期間・前年の同じ期間の数字と、一言集が並ぶ" do
      user.diaries.create!(diary_on: Date.new(2026, 12, 2), word: "今月の一言", overall_grade: "a")
      user.diaries.create!(diary_on: Date.new(2025, 12, 2), word: "去年の一言", overall_grade: "d")
      get review_path("month", "2026-12-01")
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("2026年12月の振り返り", "前の期間", "この期間", "前年の同じ期間", "25年12月",
                                       "1日 ／ 7日</span><br>（14%）", "「今月の一言」")
      expect(response.body).not_to include("「去年の一言」")
    end

    it "あなたの言葉を保存でき、もう一度開くと残っている" do
      patch review_path("half", "2026-07-01"), params: { review: { word: "折り返し点", summary: "卒業した", next_goal: "本リリース" } }
      expect(response).to redirect_to(review_path("half", "2026-07-01"))
      review = user.reviews.find_by!(kind: "half", starts_on: Date.new(2026, 7, 1))
      expect([ review.word, review.summary, review.next_goal ]).to eq([ "折り返し点", "卒業した", "本リリース" ])
      get reviews_path
      expect(response.body).to include("折り返し点")
    end

    it "長すぎる一言は保存しない" do
      patch review_path("month", "2026-12-01"), params: { review: { word: "あ" * 51 } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.reviews).to be_empty
    end

    it "1年前の同じ期間の振り返りがあれば、並べて出す" do
      user.reviews.create!(kind: "month", starts_on: Date.new(2025, 12, 1), word: "去年の師走")
      get review_path("month", "2026-12-01")
      expect(response.body).to include("1年前の同じ期間の振り返り", "「去年の師走」")
    end

    it "知らない期間の長さや日付でない物は 404" do
      get "/reviews/decade/2026-01-01"
      expect(response).to have_http_status(:not_found)
      get "/reviews/month/abc"
      expect(response).to have_http_status(:not_found)
    end
  end
end
