require "rails_helper"

RSpec.describe "総括の置き場（成長する記録 段4）", type: :request do
  let(:user) { create(:user, password: "password123") }

  before { travel_to Time.zone.local(2026, 12, 7, 9) }
  after { travel_back }

  it "ログインしていなければ開けない" do
    get summaries_path
    expect(response).to redirect_to(root_path)
  end

  context "ログインしている時" do
    before { post login_path, params: { email: user.email, password: "password123" } }

    it "新しい総括の画面に、半年〜10年分を書き出すボタンがある" do
      get new_summary_path
      expect(response.body).to include("半年分を書き出す", "10年分を書き出す",
                                       ERB::Util.html_escape(record_export_path(from: "2026-06-08", to: "2026-12-07")),
                                       ERB::Util.html_escape(record_export_path(from: "2016-12-08", to: "2026-12-07")))
    end

    it "総括を残すと、置き場と大窓Fの画面に並ぶ。他の大窓には出ない" do
      post summaries_path, params: { summary: { span: "3y", ends_on: "2026-12-07", body: "この3年、私は学び続けた。" } }
      expect(response).to redirect_to(summaries_path)
      get summaries_path
      expect(response.body).to include("3年の総括（2023年12月8日〜2026年12月7日）", "この3年、私は学び続けた。")
      get phase_path(user.phases.find_by(code: "F"))
      expect(response.body).to include("総括（半年・1年・3年・5年・10年）", "この3年、私は学び続けた。")
      get phase_path(user.phases.find_by(code: "A"))
      expect(response.body).not_to include("この3年、私は学び続けた。")
    end

    it "空の総括は残さない" do
      post summaries_path, params: { summary: { span: "half", ends_on: "2026-12-07", body: "" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(user.summaries).to be_empty
    end

    it "総括を直せる。他人の総括は開けない" do
      summary = user.summaries.create!(span: "year", ends_on: Date.new(2026, 12, 7), body: "前の文")
      patch summary_path(summary), params: { summary: { body: "直した文" } }
      expect(summary.reload.body).to eq("直した文")
      other = create(:user).summaries.create!(span: "year", ends_on: Date.new(2026, 12, 7), body: "他人の総括")
      get edit_summary_path(other)
      expect(response).to have_http_status(:not_found)
    end
  end
end
