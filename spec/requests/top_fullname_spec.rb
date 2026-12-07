require "rails_helper"

# TOP に正式な名前が出ること（2026-12-07 おぎでん決定）
RSpec.describe "TOP の正式な名前", type: :request do
  it "TOP に「曼荼羅アート64 MOGA ＜数値化による成長する記録へ＞」が出る" do
    get root_path
    expect(response.body).to include("曼荼羅アート64 MOGA ＜数値化による成長する記録へ＞")
    expect(response.body).not_to include("（仮称）")
  end
end
