require "rails_helper"

RSpec.describe ReviewStats do
  let(:user) { create(:user) }
  let(:window) { user.phases.find_by(code: "A").windows.create!(number: 1, title: "労基＆安衛", measure: :achievement_rate) }
  let(:period) { ReviewPeriod.new("month", Date.new(2026, 11, 1)) }

  before do
    travel_to Time.zone.local(2026, 12, 7, 9)
    d1 = user.diaries.create!(diary_on: Date.new(2026, 11, 2), word: "一歩ずつ", overall_grade: "a", redo_1: "早く寝る")
    user.diaries.create!(diary_on: Date.new(2026, 11, 3), overall_grade: "c")
    user.diaries.create!(diary_on: Date.new(2026, 12, 1), word: "月の外", overall_grade: "e")
    d1.diary_plans.create!(starts_at: Time.zone.parse("2026-11-02 05:00"), ends_at: Time.zone.parse("2026-11-02 06:00"), window: window, outcome: "kept")
    d1.diary_plans.create!(starts_at: Time.zone.parse("2026-11-02 07:00"), ends_at: Time.zone.parse("2026-11-02 08:00"), window: window, outcome: "missed")
    window.entries.create!(recorded_on: Date.new(2026, 11, 2), attempted_count: 20, achieved_count: 15)
    window.entries.create!(recorded_on: Date.new(2026, 12, 2), attempted_count: 9, achieved_count: 9)
  end

  after { travel_back }

  it "期間の中の轍だけを数える" do
    stats = described_class.new(user, period)
    expect(stats.written_days).to eq(2)
    expect(stats.elapsed_days).to eq(30)
    expect(stats.written_percent).to eq(7)
    expect(stats.evening_days).to eq(2)
    expect(stats.overall_grades).to eq("a" => 1, "b" => 0, "c" => 1, "d" => 0, "e" => 0)
    expect(stats.words).to eq([ [ "11月2日（月）", "一歩ずつ" ] ])
  end

  it "◎○△と小窓の記録を数える" do
    stats = described_class.new(user, period)
    expect(stats.outcomes).to eq("kept" => 1, "shifted" => 0, "missed" => 1)
    expect(stats.done_percent).to eq(50)
    expect(stats.entry_totals).to eq(count: 1, attempted: 20, achieved: 15)
    expect(stats.achieved_percent).to eq(75)
  end

  it "他人の記録は数えない" do
    other = create(:user)
    other.diaries.create!(diary_on: Date.new(2026, 11, 5), overall_grade: "a")
    expect(described_class.new(user, period).written_days).to eq(2)
  end

  it "記録の無い期間は 0 と「―」（nil）" do
    stats = described_class.new(user, ReviewPeriod.new("month", Date.new(2025, 11, 1)))
    expect(stats.written_days).to eq(0)
    expect(stats.done_percent).to be_nil
    expect(stats.achieved_percent).to be_nil
  end
end
