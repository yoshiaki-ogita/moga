# 家族が見るだけの入口の設定（2026-12-28）。持ち主本人だけが開ける
#   ここで MOGA の家族用パスワードを決めると、家族用の住所ができる。入口を閉じることもできる
class FamilyViewsController < ApplicationController
  before_action :require_login
  before_action :reject_read_only
  helper_method :family_entrance_link

  def show
  end

  def update
    if current_user.open_family_view(params[:family_password], params[:family_password_confirmation])
      redirect_to family_view_path, notice: "MOGA の家族用パスワードを決めました。家族の入口が開いています"
    else
      flash.now[:alert] = current_user.errors.full_messages.first
      render :show, status: :unprocessable_content
    end
  end

  def destroy
    current_user.close_family_view
    redirect_to family_view_path, notice: "家族の入口を閉じました", status: :see_other
  end

  private

  # 家族に送る住所。旧アドレス（onrender.com）から開いていても、独自ドメインがあればそちらで出す
  def family_entrance_link
    host = ENV.fetch("APP_HOSTS", "").split(",").map(&:strip).find { |h| h.present? && !h.end_with?(".onrender.com") }
    options = host ? { host: host, protocol: "https" } : {}
    family_entrance_url(current_user.family_view_token, **options)
  end

  def reject_read_only
    return unless read_only?

    redirect_to home_path, alert: family? ? "家族の入口は見るだけです" : "お試し中は見るだけです"
  end
end
