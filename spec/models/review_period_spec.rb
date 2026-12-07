require "rails_helper"

RSpec.describe ReviewPeriod do
  let(:day) { Date.new(2026, 12, 7) } # 月曜日

  it "週は月曜から日曜" do
    period = described_class.new("week", Date.new(2026, 12, 10))
    expect(period.range).to eq(Date.new(2026, 12, 7)..Date.new(2026, 12, 13))
    expect(period.label).to eq("2026年12月7日〜12月13日の週")
  end

  it "月・四半期・半年・1年の始まりと終わり" do
    expect(described_class.new("month", day).range).to eq(Date.new(2026, 12, 1)..Date.new(2026, 12, 31))
    expect(described_class.new("quarter", day).range).to eq(Date.new(2026, 10, 1)..Date.new(2026, 12, 31))
    expect(described_class.new("half", day).range).to eq(Date.new(2026, 7, 1)..Date.new(2026, 12, 31))
    expect(described_class.new("half", Date.new(2026, 3, 3)).range).to eq(Date.new(2026, 1, 1)..Date.new(2026, 6, 30))
    expect(described_class.new("year", day).range).to eq(Date.new(2026, 1, 1)..Date.new(2026, 12, 31))
  end

  it "名前（四半期・半年）" do
    expect(described_class.new("quarter", day).label).to eq("2026年 第4四半期（10〜12月）")
    expect(described_class.new("half", day).label).to eq("2026年 下半期（7〜12月）")
    expect(described_class.new("half", Date.new(2026, 1, 1)).label).to eq("2026年 上半期（1〜6月）")
  end

  it "前の期間・次の期間・前年の同じ期間" do
    half = described_class.new("half", day)
    expect(half.previous.starts_on).to eq(Date.new(2026, 1, 1))
    expect(half.following.starts_on).to eq(Date.new(2027, 1, 1))
    expect(half.year_ago.starts_on).to eq(Date.new(2025, 7, 1))
    expect(described_class.new("week", day).year_ago.starts_on).to eq(Date.new(2025, 12, 1))
  end

  it "数える日数は、今の期間は今日まで、これからの期間は0" do
    travel_to Time.zone.local(2026, 12, 7, 9) do
      expect(described_class.new("month", day).elapsed_days).to eq(7)
      expect(described_class.new("month", Date.new(2027, 1, 1)).elapsed_days).to eq(0)
      expect(described_class.new("month", Date.new(2026, 11, 1)).elapsed_days).to eq(30)
    end
  end

  it "知らない期間の長さは受け付けない" do
    expect { described_class.new("decade", day) }.to raise_error(ArgumentError)
  end
end
