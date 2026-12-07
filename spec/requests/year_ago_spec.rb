require "rails_helper"

RSpec.describe "1年前の今日（成長する記録 段1）", type: :request do
  let(:user) { create(:user, password: "password123") }
  let(:window) { user.phases.find_by(code: "A").windows.create!(number: 1, title: "労基＆安衛", measure: :achievement_rate) }

  before do
    post login_path, params: { email: user.email, password: "password123" }
  end

  it "1年前に何も書いていない日は、来年の今日に出てくることを知らせる" do
    get diary_path("2026-12-07")
    expect(response.body).to include("1年前の今日", "2025年12月7日（日）", "今日書いたことが、来年の今日ここに出てきます。")
  end

  it "1年前の同じ日の轍と小窓の記録を、轍の画面の下に出す" do
    diary = user.diaries.create!(diary_on: Date.new(2025, 12, 7), word: "一歩ずつ", must_do: "過去問20問",
                                 overall_grade: "b", overall_comment: "まずまず")
    diary.diary_plans.create!(starts_at: Time.zone.parse("2025-12-07 05:00"), ends_at: Time.zone.parse("2025-12-07 06:00"),
                              window: window, memo: "労基の復習", outcome: "kept")
    window.entries.create!(recorded_on: Date.new(2025, 12, 7), title: "朝の過去問", attempted_count: 20, achieved_count: 16)

    get diary_path("2026-12-07")
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("「一歩ずつ」", "過去問20問", "5:00〜6:00", "A1 労基＆安衛", "労基の復習", "◎ 予定どおり",
                                     "今日は全体で？：b やや良い（まずまず）", "朝の過去問", "やった数 20・できた数 16",
                                     "一年前は、こうだったのか！")
  end

  it "1年前の前の日の記録は出さない" do
    user.diaries.create!(diary_on: Date.new(2025, 12, 6), word: "前の日の一言")
    get diary_path("2026-12-07")
    expect(response.body).not_to include("前の日の一言")
  end
end
