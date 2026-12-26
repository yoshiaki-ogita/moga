require "rails_helper"

# 限定公開の名簿（2026-12-25 作者の決定）
RSpec.describe SignupAllowlist do
  around do |example|
    original = ENV.fetch(described_class::ENV_KEY, nil)
    example.run
  ensure
    ENV[described_class::ENV_KEY] = original
  end

  it "名簿のアドレスは、大文字・前後の空白がちがっても許される" do
    ENV[described_class::ENV_KEY] = "a@example.com, B@Example.com "
    expect(described_class.allowed?(" b@example.COM")).to be true
    expect(described_class.allowed?("c@example.com")).to be false
  end

  it "開発とテストで名簿を書いていない時は、だれでも登録できる" do
    ENV.delete(described_class::ENV_KEY)
    expect(described_class.allowed?("anyone@example.com")).to be true
  end

  it "本番で名簿を書いていない時は、だれも新しく登録できない" do
    ENV.delete(described_class::ENV_KEY)
    allow(Rails.env).to receive(:production?).and_return(true)
    expect(described_class.allowed?("anyone@example.com")).to be false
  end

  it "名簿が空の文字なら、だれも新しく登録できない" do
    ENV[described_class::ENV_KEY] = ""
    expect(described_class.allowed?("anyone@example.com")).to be false
  end
end
