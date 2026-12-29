class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  helper_method :current_user, :logged_in?, :demo?, :family?, :read_only?

  # お試し中に許す書き込み：ログアウト、ログイン、お試しに入り直す、新しく登録する
  DEMO_ALLOWED = %w[sessions#destroy sessions#create demo_sessions#create users#create family_sessions#create].freeze

  # 家族が見るだけの入口で入った人に許す書き込み：ログアウトと、家族の入口に入り直すこと
  #   （同じ住所をもう一度開いて「開く」を押した時に止めない。2026-12-30 作者の試しで見つかった）
  FAMILY_ALLOWED = %w[sessions#destroy family_sessions#create].freeze

  # 家族の札が古くなっていないか（入口を閉じた・家族用パスワードを変えた時は外に出す）
  before_action :expire_stale_family_view
  # お試しの見本の利用者は見るだけ（書き込み・削除を止める）
  before_action :block_demo_writes
  # 家族は見るだけ（書き込み・削除を止める）
  before_action :block_family_writes

  private

  # ログイン状態にする（セッションに利用者の番号を覚えさせる）
  def log_in(user)
    reset_session
    session[:user_id] = user.id
  end

  # いまログインしている利用者（いなければ nil）
  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  # お試しの見本の利用者でログインしているか
  def demo?
    current_user&.email == DemoAccount::EMAIL
  end

  # 家族が見るだけの入口で入っているか（2026-12-28）
  def family?
    session[:family_view].present? && logged_in?
  end

  # 見るだけの人（お試し・家族）か。パスワードを変える画面などを出さない・開かせない時に使う
  def read_only?
    demo? || family?
  end

  # 家族として入る：持ち主の帳面を、見るだけで開く
  def log_in_as_family(owner)
    reset_session
    session[:user_id] = owner.id
    session[:family_view] = owner.family_view_stamp
  end

  def expire_stale_family_view
    return if session[:family_view].blank?
    return if current_user&.family_view_open? && session[:family_view] == current_user.family_view_stamp

    log_out
    redirect_to root_path, alert: "家族の入口が閉じられたか、家族用パスワードが変わりました"
  end

  def block_family_writes
    return if request.get? || request.head? || !family?
    return if FAMILY_ALLOWED.include?("#{controller_name}##{action_name}")

    redirect_back fallback_location: home_path, status: :see_other,
                  alert: "家族の入口は見るだけです。書き込みはできません"
  end

  def block_demo_writes
    return if request.get? || request.head? || !demo?
    return if DEMO_ALLOWED.include?("#{controller_name}##{action_name}")

    redirect_back fallback_location: home_path, status: :see_other,
                  alert: "お試し中は見るだけです。書き込むには、ログアウトして自分で登録してください"
  end

  # ログアウトする（セッションを空にする）
  def log_out
    reset_session
    @current_user = nil
  end

  # ログインしていない人を TOP ページへ戻す（11/7 決裁）
  def require_login
    return if logged_in?

    redirect_to root_path, alert: "ログインしてください"
  end
end
