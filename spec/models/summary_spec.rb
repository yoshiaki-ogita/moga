require "rails_helper"

RSpec.describe Summary do
  it "期間は、総括した日からさかのぼって決める" do
    expect(described_class.starts_on_for("half", Date.new(2026, 12, 31))).to eq(Date.new(2026, 7, 1))
    expect(described_class.starts_on_for("year", Date.new(2026, 12, 7))).to eq(Date.new(2025, 12, 8))
    expect(described_class.starts_on_for("10y", Date.new(2026, 12, 7))).to eq(Date.new(2016, 12, 8))
    expect(described_class.starts_on_for("half", Date.new(2026, 6, 30))).to eq(Date.new(2026, 1, 1))
  end

  it "知らない期間の長さは受け付けない" do
    summary = create(:user).summaries.build(span: "2y", ends_on: Date.current, body: "文")
    expect(summary).not_to be_valid
  end
end
