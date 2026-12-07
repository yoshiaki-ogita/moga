# 総括（成長する記録 段4）。半年・1年・3年・5年・10年ごとに1つの文章
#   期間は「総括した日（ends_on）」から、さかのぼって決める（例：3年＝ends_on の3年前の翌日から ends_on まで）
#   書き方の例：「この期間の記録を書き出す」で作った文章を Claude に渡し、1000字くらいの総括を書いてもらって貼る
class Summary < ApplicationRecord
  # 期間の長さ：名前と月数
  SPANS = {
    "half" => [ "半年", 6 ],
    "year" => [ "1年", 12 ],
    "3y" => [ "3年", 36 ],
    "5y" => [ "5年", 60 ],
    "10y" => [ "10年", 120 ]
  }.freeze

  belongs_to :user

  validates :span, inclusion: { in: SPANS.keys }
  validates :ends_on, presence: true, uniqueness: { scope: %i[user_id span] }
  validates :body, presence: true, length: { maximum: 5000 }

  scope :recent, -> { order(ends_on: :desc, created_at: :desc) }

  # その長さの期間の始まり（総括した日からさかのぼる）
  def self.starts_on_for(span, ends_on)
    (ends_on + 1).months_ago(SPANS.fetch(span)[1])
  end

  def span_label
    SPANS.dig(span, 0)
  end

  def starts_on
    self.class.starts_on_for(span, ends_on)
  end

  # 「3年の総括（2023年12月8日〜2026年12月7日）」
  def title
    "#{span_label}の総括（#{starts_on.strftime('%Y年%-m月%-d日')}〜#{ends_on.strftime('%Y年%-m月%-d日')}）"
  end
end
