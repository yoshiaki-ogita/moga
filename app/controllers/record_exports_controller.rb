# 「この期間の記録を書き出す」（成長する記録 段3）
#   例：/record_export?from=2026-12-01&to=2026-12-31 を開くと、その期間の記録がテキストの書類で手元に届く
class RecordExportsController < ApplicationController
  before_action :require_login

  def show
    from = Date.iso8601(params[:from].to_s)
    to = Date.iso8601(params[:to].to_s)
    raise ActiveRecord::RecordNotFound unless RecordExport.valid_range?(from, to)

    export = RecordExport.new(current_user, from, to)
    send_data export.to_text, filename: export.filename, type: "text/plain; charset=utf-8", disposition: "attachment"
  rescue Date::Error
    raise ActiveRecord::RecordNotFound
  end
end
