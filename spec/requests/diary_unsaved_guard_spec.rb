require "rails_helper"

# 2026-12-21：轍の下書きが「保存する」の前の再読み込みで消え、19日の分が18日の轍に入った件の再発防止
RSpec.describe "轍の書いた文字を消さないための守り", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:user) { create(:user, password: "password123") }
  let!(:window) { user.phases.find_by(code: "D").windows.create!(number: 1, title: "長距離ウォーキング") }

  before do
    travel_to Time.zone.local(2026, 12, 21, 21, 0)
    post login_path, params: { email: user.email, password: "password123" }
  end

  after { travel_back }

  describe "今日でない日の轍の知らせ" do
    it "昨日の轍を開くと「これは12月20日（日）（昨日）の轍です。今日は12月21日（月）です」と出る" do
      get diary_path("2026-12-20")
      expect(response.body).to include("12月20日（日）（昨日）", "今日は <strong>12月21日（月）</strong> です", "wadachi-day__notice")
    end

    it "3日前・明日も、今日から見ていつかを出す" do
      get diary_path("2026-12-18")
      expect(response.body).to include("12月18日（金）（3日前）")
      get diary_path("2026-12-22")
      expect(response.body).to include("12月22日（火）（明日）")
    end

    it "今日の轍には、この知らせを出さない" do
      get diary_path("2026-12-21")
      expect(response.body).not_to include("wadachi-day__notice")
    end
  end

  describe "保存の前の確かめ" do
    it "「保存する」のすぐ上に、どの日の轍に保存するかを出す" do
      get diary_path("2026-12-18")
      expect(response.body).to include("<strong>12月18日（金）の轍</strong>に保存します")
    end

    it "画面を離れる前に止める係（unsaved-changes）が付き、最初は「まだ保存していません」の帯を隠している" do
      get diary_path("2026-12-21")
      html = Nokogiri::HTML(response.body)
      form = html.at_css("form[data-controller='unsaved-changes']")
      expect(form).to be_present
      expect(form["data-unsaved-changes-dirty-value"]).to eq("false")
      expect(form["data-action"]).to include("input->unsaved-changes#markDirty", "submit->unsaved-changes#submit")
      expect(html.at_css(".wadachi-unsaved")["hidden"]).not_to be_nil
    end

    it "書き方の欄に「保存する」を押す前に移ると消えることを書いておく" do
      get diary_path("2026-12-21")
      expect(response.body).to include("押す前に再読み込みや別の画面へ移ると、書いた文字は消えます")
    end
  end

  describe "50文字を超えて打てないようにする" do
    it "一言の欄はすべて50文字まで、③は1000文字までしか打てない" do
      get diary_path("2026-12-21")
      html = Nokogiri::HTML(response.body)
      %w[diary[word] diary[mind_comment] diary[redo_1] diary[joy] diary[diary_plans_attributes][0][memo]].each do |name|
        expect(html.at_css("[name='#{name}']")["maxlength"]).to eq("50"), name
      end
      expect(html.at_css("[name='diary[must_do]']")["maxlength"]).to eq("1000")
    end
  end

  describe "保存できなかった時" do
    it "理由を画面の上と「保存する」の上の2か所に出し、書いた文字は残したまま「まだ保存していません」の状態にする" do
      patch diary_path("2026-12-21"), params: { diary: { word: "あ" * 51, must_do: "ウォーキング" } }
      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body.scan("まだ保存されていません。次の所を直して").size).to eq(2)
      html = Nokogiri::HTML(response.body)
      expect(html.at_css("form[data-controller='unsaved-changes']")["data-unsaved-changes-dirty-value"]).to eq("true")
      expect(html.at_css("[name='diary[must_do]']").text).to include("ウォーキング")
      expect(user.diaries).to be_empty
    end
  end
end
