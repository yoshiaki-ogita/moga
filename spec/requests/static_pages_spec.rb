require "rails_helper"

RSpec.describe "StaticPages", type: :request do
  describe "GET /" do
    it "TOPページが表示される" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("育てられる記録")
    end

    it "キャッチフレーズ・曼荼羅の見本・3つの歩みが表示される" do
      get root_path
      expect(response.body).to include('MOGAの<span class="top__maru">◯</span>は、あなた自身です。')
      expect(response.body).to include("曼荼羅の見本")
      expect(response.body).to include("毎日、課題と記録を1行残す")
    end

    it "TOP の言葉は「大窓」「小窓」にそろい、「局面」は出ない（使い勝手の点検 1）" do
      get root_path
      expect(response.body).to include("8つの大窓と64の小窓", "進んだ大窓です")
      expect(response.body).not_to include("局面")
    end
  end
end
