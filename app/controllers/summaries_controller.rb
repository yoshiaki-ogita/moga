# 総括（成長する記録 段4）：大窓F（私の現在・過去・未来）に置く「結論」
#   半年・1年・3年・5年・10年の文章を残す。消すボタンは置かない（大切な記録なので、直すだけ）
class SummariesController < ApplicationController
  before_action :require_login
  before_action :set_summary, only: %i[edit update]

  def index
    @summaries = current_user.summaries.recent
  end

  def new
    @summary = current_user.summaries.build(span: params[:span].presence_in(Summary::SPANS.keys) || "half",
                                            ends_on: Date.current)
  end

  def create
    @summary = current_user.summaries.build(summary_params)
    if @summary.save
      redirect_to summaries_path, notice: "#{@summary.span_label}の総括を残しました"
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit; end

  def update
    if @summary.update(summary_params)
      redirect_to summaries_path, notice: "#{@summary.span_label}の総括を直しました"
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_summary
    @summary = current_user.summaries.find(params[:id])
  end

  def summary_params
    params.require(:summary).permit(:span, :ends_on, :body)
  end
end
