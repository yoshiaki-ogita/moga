require "rails_helper"

# 困った時に出るお知らせの画面（public/ の 400・404・422・500・406）
# 英語のままだと、何が起きたか分からず不安になるため、日本語にして Home へ戻れるようにした
RSpec.describe "お知らせの画面（エラー画面）" do
  pages = {
    "400.html" => "送られた内容を受け取れませんでした",
    "404.html" => "お探しの画面は見つかりませんでした",
    "422.html" => "この操作は受け付けられませんでした",
    "500.html" => "申し訳ありません。MOGA で問題が起きました",
    "406-unsupported-browser.html" => "この端末のブラウザでは MOGA を開けません"
  }

  pages.each do |file, heading|
    describe file do
      let(:html) { Rails.public_path.join(file).read }

      it "日本語の画面で、見出しは「#{heading}」" do
        expect(html).to include('<html lang="ja">')
        expect(html).to include("<h1>#{heading}</h1>")
      end

      it "記録が消えていないことを伝え、Home に戻る道がある" do
        expect(html).to include("あなたの記録は消えていません。")
        expect(html).to include('href="/home"')
      end

      it "英語の決まり文句が残っていない" do
        expect(html).not_to include("We're sorry")
        expect(html).not_to include("The page you were looking for")
      end
    end
  end
end
