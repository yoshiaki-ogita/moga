# 家族が見るだけの入口（2026-12-28）
#   たとえ：家の合鍵ではなく「ガラス越しに見られる窓」。家族は中を見られるが、何も動かせない。
#   ・家族用の住所（/family/トークン）と、MOGA の家族用パスワードの2つがそろって、初めて入れる
#   ・家族用パスワードは bcrypt でハッシュ化して保存する（MOGA のパスワードとは別もの）
#   ・入口を閉じると、住所もパスワードも消え、入っていた家族も外に出される
module FamilyView
  extend ActiveSupport::Concern

  FAMILY_PASSWORD_MIN = 8

  included do
    has_secure_password :family_password, validations: false
    validates :family_password, length: { minimum: FAMILY_PASSWORD_MIN }, confirmation: true, allow_nil: true
  end

  class_methods do
    # 家族用の住所から、その入口の持ち主を探す（入口が閉じていれば nil）
    def find_by_family_view_token(token)
      return if token.blank?

      where.not(family_password_digest: nil).find_by(family_view_token: token.to_s)
    end
  end

  # 入口が開いているか
  def family_view_open?
    family_password_digest.present? && family_view_token.present?
  end

  # 家族用パスワードを決める（変える）。住所がまだ無ければ作る。住所は変えない（家族に送り直さなくてよい）
  def open_family_view(password, confirmation)
    if password.blank?
      errors.add(:family_password, :blank)
      return false
    end

    self.family_password = password
    self.family_password_confirmation = confirmation
    self.family_view_token ||= SecureRandom.urlsafe_base64(16)
    save
  end

  # 入口を閉じる：住所もパスワードも消す
  def close_family_view
    update_columns(family_view_token: nil, family_password_digest: nil, updated_at: Time.current)
  end

  # 家族の札（セッション）が今も有効かを確かめるための印。パスワードを変えたり閉じたりすると変わる
  def family_view_stamp
    return if family_password_digest.blank?

    Digest::SHA256.hexdigest(family_password_digest)[0, 16]
  end
end
