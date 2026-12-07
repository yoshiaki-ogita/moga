# 振り返りの「期間」（成長する記録 段2）。表には保存しない、ただの計算の部品
#   週は月曜から日曜、四半期は1〜3月・4〜6月・7〜9月・10〜12月、半年は1〜6月・7〜12月
#   たとえ：カレンダーに引く囲みの線。線の引き方（週・月…）と、どの日から始まるかで決まる
class ReviewPeriod
  KINDS = {
    "week" => "週",
    "month" => "月",
    "quarter" => "四半期",
    "half" => "半年",
    "year" => "1年"
  }.freeze

  attr_reader :kind, :starts_on

  # 期間の中のどの日を渡しても、その期間の始まりの日にそろえる
  def initialize(kind, date)
    raise ArgumentError, "kind: #{kind}" unless KINDS.key?(kind)

    @kind = kind
    @starts_on = self.class.beginning(kind, date)
  end

  def self.beginning(kind, date)
    case kind
    when "week" then date.beginning_of_week(:monday)
    when "month" then date.beginning_of_month
    when "quarter" then date.beginning_of_quarter
    when "half" then Date.new(date.year, date.month <= 6 ? 1 : 7, 1)
    when "year" then date.beginning_of_year
    end
  end

  def ends_on
    case kind
    when "week" then starts_on + 6
    when "month" then starts_on.end_of_month
    when "quarter" then starts_on.end_of_quarter
    when "half" then (starts_on >> 5).end_of_month
    when "year" then starts_on.end_of_year
    end
  end

  def range
    starts_on..ends_on
  end

  def kind_label
    KINDS[kind]
  end

  # 前の期間・次の期間・前年の同じ期間
  def previous
    self.class.new(kind, starts_on - 1)
  end

  def following
    self.class.new(kind, ends_on + 1)
  end

  def year_ago
    self.class.new(kind, starts_on.prev_year)
  end

  # 今日を含む期間か
  def current?
    range.cover?(Date.current)
  end

  # 数える日数：終わった期間は全部の日、今の期間は今日まで、これからの期間は0
  def elapsed_days
    last = [ ends_on, Date.current ].min
    last < starts_on ? 0 : (last - starts_on).to_i + 1
  end

  def days
    (ends_on - starts_on).to_i + 1
  end

  # 「2026年12月」「2026年 第4四半期（10〜12月）」のような名前
  def label
    case kind
    when "week" then week_label
    when "month" then starts_on.strftime("%Y年%-m月")
    when "quarter" then "#{starts_on.year}年 第#{quarter_number}四半期#{month_span}"
    when "half" then "#{starts_on.year}年 #{half_name}#{month_span}"
    when "year" then "#{starts_on.year}年"
    end
  end

  # 表の見出しに使う短い名前
  def short_label
    case kind
    when "week" then "#{starts_on.strftime('%y/%-m/%-d')}〜"
    when "month" then starts_on.strftime("%y年%-m月")
    when "quarter" then "#{short_year}年 第#{quarter_number}四半期"
    when "half" then "#{short_year}年 #{half_name}"
    when "year" then "#{starts_on.year}年"
    end
  end

  def to_param
    starts_on.iso8601
  end

  private

  def quarter_number
    ((starts_on.month - 1) / 3) + 1
  end

  def half_name
    starts_on.month == 1 ? "上半期" : "下半期"
  end

  # 「2026年12月7日〜12月13日の週」
  def week_label
    "#{starts_on.strftime('%Y年%-m月%-d日')}〜#{ends_on.strftime('%-m月%-d日')}の週"
  end

  # 「（10〜12月）」
  def month_span
    "（#{starts_on.month}〜#{ends_on.month}月）"
  end

  def short_year
    starts_on.year % 100
  end
end
