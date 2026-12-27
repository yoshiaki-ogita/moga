# 家族が見るだけの入口（2026-12-28）
#   家族は、家族用の住所（/family/トークン）を開き、MOGA の家族用パスワードを入れて入る。
#   入った後は見るだけ。書き込みは ApplicationController#block_family_writes で止める
class FamilySessionsController < ApplicationController
  # 総当たりで試されないよう、ログインと同じく同じ相手（IP アドレス）からは3分間に10回まで
  rate_limit to: SessionsController::LOGIN_LIMIT, within: SessionsController::LOGIN_WITHIN, only: :create,
             store: SessionsController::RATE_LIMIT_STORE, name: "family",
             with: -> { too_many_attempts }
  # 同じ入口には、どこから来ても15分間に10回まで
  rate_limit to: SessionsController::EMAIL_LIMIT, within: SessionsController::EMAIL_WITHIN, only: :create,
             store: SessionsController::RATE_LIMIT_STORE, name: "family_token",
             by: -> { params[:token].to_s }, with: -> { too_many_attempts }

  before_action :set_owner

  def new
  end

  def create
    unless @owner.authenticate_family_password(params[:family_password].to_s)
      flash.now[:alert] = "MOGA の家族用パスワードが違います"
      return render :new, status: :unprocessable_content
    end

    log_in_as_family(@owner)
    redirect_to home_path, notice: "ようこそ。#{@owner.name} の MOGA です（見るだけ）"
  end

  private

  # 住所が違う・入口が閉じている時は、TOP へ（どちらかは教えない）
  def set_owner
    @owner = User.find_by_family_view_token(params[:token])
    redirect_to root_path, alert: "この家族の入口は、今は開いていません" unless @owner
  end

  def too_many_attempts
    flash.now[:alert] = "試みが多すぎます。しばらく待ってから、もう一度お試しください"
    @owner ||= User.find_by_family_view_token(params[:token])
    return redirect_to(root_path) unless @owner

    render :new, status: :too_many_requests
  end
end
