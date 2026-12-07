# 振り返り（成長する記録 段2）：週・月・四半期・半年・1年
#   数字は轍と小窓の記録から毎回計算し、前の期間・前年の同じ期間と並べる
#   あなたが書く言葉（一言・振り返り・次の期間へ）だけを保存する
class ReviewsController < ApplicationController
  before_action :require_login
  before_action :set_period, only: %i[show update]
  before_action :redirect_to_period_start, only: :show

  # 振り返りの入口：今の週・月・四半期・半年・1年
  def index
    @periods = ReviewPeriod::KINDS.keys.map { |kind| ReviewPeriod.new(kind, Date.current) }
    @reviews = current_user.reviews.index_for(@periods)
    @written = current_user.reviews.written.limit(20)
  end

  def show
    prepare_page
  end

  def update
    if @review.update(review_params)
      redirect_to review_path(@period.kind, @period), notice: "#{@period.label}の振り返りを保存しました"
    else
      prepare_page
      render :show, status: :unprocessable_content
    end
  end

  private

  # 住所の期間の長さと日付から、期間とその振り返りを用意する
  def set_period
    @period = ReviewPeriod.new(params[:kind], Date.iso8601(params[:date]))
    @review = Review.for(current_user, @period)
  rescue Date::Error
    raise ActiveRecord::RecordNotFound
  end

  # 期間の途中の日を渡されても、始まりの日の住所にそろえる
  def redirect_to_period_start
    redirect_to review_path(@period.kind, @period) unless params[:date] == @period.to_param
  end

  # この期間・前の期間・前年の同じ期間の数字
  def prepare_page
    @columns = [
      [ "前の期間", ReviewStats.new(current_user, @period.previous) ],
      [ "この期間", ReviewStats.new(current_user, @period) ],
      [ "前年の同じ期間", ReviewStats.new(current_user, @period.year_ago) ]
    ]
    @stats = @columns[1][1]
    @year_ago_review = current_user.reviews.find_by(kind: @period.kind, starts_on: @period.year_ago.starts_on)
  end

  def review_params
    params.require(:review).permit(:word, :summary, :next_goal)
  end
end
