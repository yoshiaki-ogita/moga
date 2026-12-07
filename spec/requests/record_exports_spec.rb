require "rails_helper"

RSpec.describe "この期間の記録を書き出す（成長する記録 段3）", type: :request do
  let(:user) { create(:user, password: "password123") }
  let(:window) { user.phases.find_by(code: "A").windows.create!(number: 1, title: "労基＆安衛", measure: :achievement_rate) }

  before { travel_to Time.zone.local(2026, 12, 7, 9) }
  after { travel_back }

  it "ログインしていなければ書き出せない" do
    get record_export_path(from: "2026-12-01", to: "2026-12-31")
    expect(response).to redirect_to(root_path)
  end

  context "ログインしている時" do
    before { post login_path, params: { email: user.email, password: "password123" } }

    it "期間の轍・小窓の記録・済んだ課題・振り返りを、1つのテキストにまとめて渡す" do
      diary = user.diaries.create!(diary_on: Date.new(2026, 12, 2), word: "一歩ずつ", must_do: "過去問20問",
                                   overall_grade: "a", overall_comment: "晴れ", redo_1: "早く寝る", joy: "電話が来た")
      diary.diary_plans.create!(starts_at: Time.zone.parse("2026-12-02 05:00"), ends_at: Time.zone.parse("2026-12-02 06:00"),
                                window: window, memo: "復習", outcome: "kept")
      window.entries.create!(recorded_on: Date.new(2026, 12, 2), title: "朝の過去問", body: "労基の32条", attempted_count: 20, achieved_count: 16)
      window.plans.create!(title: "第1章を読む", done_at: Time.zone.parse("2026-12-03 10:00"))
      user.reviews.create!(kind: "week", starts_on: Date.new(2026, 11, 30), word: "良い週")
      user.diaries.create!(diary_on: Date.new(2026, 11, 30), word: "期間の外")

      get record_export_path(from: "2026-12-01", to: "2026-12-31")
      expect(response).to have_http_status(:ok)
      expect(response.headers["Content-Disposition"]).to include("attachment")
      expect(response.media_type).to eq("text/plain")
      text = response.body.force_encoding("UTF-8")
      expect(text).to include("期間：2026年12月1日〜2026年12月31日（31日間）", "A1 労基＆安衛", "今日の一言：一歩ずつ",
                              "今日必ずやること：過去問20問", "5:00〜6:00　A1 労基＆安衛　復習　◎ 予定どおり",
                              "評価 今日は全体で？：a 良い！ 晴れ", "やり直せるなら：早く寝る", "今日嬉しかったことは？ 電話が来た",
                              "「朝の過去問」　やった数 20・できた数 16", "労基の32条", "第1章を読む", "1000字くらいで総括")
      expect(text).not_to include("期間の外", "良い週")
    end

    it "他人の記録は書き出さない" do
      other = create(:user)
      other.diaries.create!(diary_on: Date.new(2026, 12, 2), word: "他人の一言")
      get record_export_path(from: "2026-12-01", to: "2026-12-31")
      expect(response.body.force_encoding("UTF-8")).not_to include("他人の一言")
    end

    it "10年より長い期間・逆さの期間・日付でない物は 404" do
      get record_export_path(from: "2010-01-01", to: "2026-12-31")
      expect(response).to have_http_status(:not_found)
      get record_export_path(from: "2026-12-31", to: "2026-12-01")
      expect(response).to have_http_status(:not_found)
      get record_export_path(from: "abc", to: "2026-12-01")
      expect(response).to have_http_status(:not_found)
    end

    it "振り返りの画面に、書き出すボタンがある" do
      get review_path("month", "2026-12-01")
      expect(response.body).to include("この期間の記録を書き出す", ERB::Util.html_escape(record_export_path(from: "2026-12-01", to: "2026-12-31")))
    end
  end
end
