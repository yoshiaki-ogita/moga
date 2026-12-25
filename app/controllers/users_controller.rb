class UsersController < ApplicationController
  # 新規登録の回数制限（本リリース前のコード点検、2026-12-03）：同じ相手（IP アドレス）からは、1時間に5回まで。
  # 機械で偽の利用者を大量に作られ、データベースがいっぱいになるのを入口で止める。
  # ふつうの人の登録は1回なので、何も変わらない。ログインと同じ形で、この画面専用の記憶の箱に数える
  RATE_LIMIT_STORE = ActiveSupport::Cache::MemoryStore.new
  SIGNUP_LIMIT = 5
  SIGNUP_WITHIN = 1.hour

  rate_limit to: SIGNUP_LIMIT, within: SIGNUP_WITHIN, only: :create, store: RATE_LIMIT_STORE,
             with: -> { too_many_signups }

  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @user.require_terms_agreement = true
    # 限定公開（2026-12-25 作者の決定）：名簿にないメールアドレスは登録しない
    return closed_signup unless SignupAllowlist.allowed?(@user.email)

    if @user.save
      log_in(@user)
      redirect_to home_path, notice: "ユーザー登録が完了しました"
    else
      flash.now[:alert] = "ユーザー登録に失敗しました"
      render :new, status: :unprocessable_content
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation, :terms_agreement)
  end

  # 名簿にない時：だれが登録済みかは知らせず、限定公開であることと「お試しで見る」を伝える
  def closed_signup
    @user.password = @user.password_confirmation = nil
    flash.now[:alert] = "このメールアドレスは、まだ登録の名簿にありません。作者（おぎでん）にお知らせください"
    render :new, status: :forbidden
  end

  # 回数を超えた時：しばらく待ってもらう（入力した内容が正しくても、この間は登録しない）
  def too_many_signups
    @user = User.new(user_params.except(:password, :password_confirmation))
    flash.now[:alert] = "登録の試みが多すぎます。しばらく待ってから、もう一度お試しください"
    render :new, status: :too_many_requests
  end
end
