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

    it "名前の由来が TOP に出る（#184 SPF のご意見）" do
      get root_path
      expect(response.body).to include("MOGA ＝ Make Ogita Great Again", "O は ◯。◯の中は、あなたです。",
                                       "あなたを、再び偉大に！ あなたを、再び元気に！")
    end

    it "見本の曼荼羅にテーマの名前と、数え方の例が出る（#185 SPF のご意見）" do
      get root_path
      expect(response.body).to include("資格取得", "地域の防災", "家計", "健康", "音楽と読書", "暮らしの舵取り", "美術", "学び直し")
      expect(response.body).to include("例：資格取得の窓　今日は 20問解いて 11問正解 → 55%。まだ薄い青です。")
    end
  end
end
