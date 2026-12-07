require "rails_helper"

RSpec.describe YearAgoDay do
  let(:user) { create(:user) }
  let(:window) { user.phases.find_by(code: "A").windows.create!(number: 1, title: "労基＆安衛", measure: :achievement_rate) }

  it "ちょうど1年前の日を見る" do
    expect(described_class.new(user, Date.new(2026, 12, 7)).date).to eq(Date.new(2025, 12, 7))
  end

  it "うるう日の1年後（2月28日）は、2月29日ではなく前の年の2月28日を見る。2028年2月29日は2027年2月28日を見る" do
    expect(described_class.new(user, Date.new(2028, 2, 29)).date).to eq(Date.new(2027, 2, 28))
  end

  it "何も書いていなければ空" do
    expect(described_class.new(user, Date.new(2026, 12, 7))).to be_empty
  end

  it "1年前の轍の評価・やり直せるなら・自信を育てた出来事のうち、書いた物だけを集める" do
    user.diaries.create!(diary_on: Date.new(2025, 12, 7), word: "一歩ずつ", mind_grade: "a", mind_comment: "晴れやか",
                         redo_1: "早く寝る", joy: "電話が来た")
    year_ago = described_class.new(user, Date.new(2026, 12, 7))
    expect(year_ago).not_to be_empty
    expect(year_ago.grades).to eq([ [ "心（メンタル）", "a 良い！", "晴れやか" ] ])
    expect(year_ago.redos).to eq([ "早く寝る" ])
    expect(year_ago.confidences).to eq([ [ "今日嬉しかったことは？", "電話が来た" ] ])
  end

  it "1年前の同じ日の小窓の記録だけを集め、他人の記録は入れない" do
    window.entries.create!(recorded_on: Date.new(2025, 12, 7), attempted_count: 20, achieved_count: 16)
    window.entries.create!(recorded_on: Date.new(2025, 12, 8), attempted_count: 5, achieved_count: 5)
    other = create(:user)
    other.phases.find_by(code: "A").windows.create!(number: 1, title: "他人の窓")
         .entries.create!(recorded_on: Date.new(2025, 12, 7), attempted_count: 1, achieved_count: 1)
    expect(described_class.new(user, Date.new(2026, 12, 7)).entries.map(&:attempted_count)).to eq([ 20 ])
  end
end
