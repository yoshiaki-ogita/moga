# 新しく登録できる人の名簿（限定公開。2026-12-25 作者の決定）
#   たとえ：家の玄関に貼った「来てよい人の名前の紙」。紙に名前がある人だけが、新しく鍵を作れる
#   名簿は Render の環境変数 SIGNUP_ALLOWED_EMAILS に、メールアドレスをカンマ区切りで書く
#   例）SIGNUP_ALLOWED_EMAILS=tsuma@example.com,musuko1@example.com
#   ・本番で名簿が空なら、だれも新しく登録できない（すでにある利用者のログインは今まで通り）
#   ・開発とテストで名簿を書いていない時は、だれでも登録できる（試しやすくするため）
class SignupAllowlist
  ENV_KEY = "SIGNUP_ALLOWED_EMAILS".freeze

  def self.allowed?(email)
    list = emails
    list.nil? || list.include?(normalize(email))
  end

  # 名簿のメールアドレス（小文字・前後の空白なし）。開発とテストで書いていない時は nil＝制限なし
  def self.emails
    raw = ENV.fetch(ENV_KEY, nil)
    return nil if raw.nil? && !Rails.env.production?

    raw.to_s.split(",").map { |address| normalize(address) }.compact_blank
  end

  def self.normalize(email)
    email.to_s.strip.downcase
  end
  private_class_method :normalize
end
