# 轍の日付の言い方（2026-12-21：今日でない日の轍に書いてしまった件の再発防止）
module WadachiDayHelper
  WEEKDAYS = %w[日 月 火 水 木 金 土].freeze

  # 「12月18日（金）」
  def wadachi_day_label(date)
    "#{date.month}月#{date.day}日（#{WEEKDAYS[date.wday]}）"
  end

  # 今日から見て、その日がいつか（「昨日」「明日」「3日前」「2日後」）
  def wadachi_relative_day(date, today: Date.current)
    diff = (date - today).to_i
    case diff
    when 0 then "今日"
    when -1 then "昨日"
    when 1 then "明日"
    else diff.negative? ? "#{-diff}日前" : "#{diff}日後"
    end
  end
end
