require "rails_helper"

# ログに残してはいけない値が [FILTERED] に置き換わるかの確かめ
# （受付名簿の暗証番号を黒く塗る役目）
RSpec.describe "ログの黒塗り（filter_parameters）" do
  let(:filter) { ActiveSupport::ParameterFilter.new(Rails.application.config.filter_parameters) }

  it "二段階認証の6桁の数字（code）はログに残らない" do
    filtered = filter.filter("code" => "123456")
    expect(filtered["code"]).to eq "[FILTERED]"
  end

  it "予備の鍵（code）もログに残らない" do
    filtered = filter.filter("code" => "a1b2-c3d4")
    expect(filtered["code"]).to eq "[FILTERED]"
  end

  it "パスワードとメールはこれまでどおりログに残らない" do
    filtered = filter.filter("password" => "secret-pass", "email" => "hanako@example.com")
    expect(filtered.values).to all(eq "[FILTERED]")
  end

  it "記録の中身など、隠す必要のない値はそのまま残る" do
    filtered = filter.filter("memo" => "今日は庭仕事をした")
    expect(filtered["memo"]).to eq "今日は庭仕事をした"
  end
end
