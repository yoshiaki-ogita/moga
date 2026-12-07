# 振り返り（成長する記録 段2）。週・月・四半期・半年・1年ごとに1つ
#   残すのは、あなたが書く言葉（この期間を一言で・振り返り・次の期間へ）だけ
#   数字は ReviewStats が毎回、轍と小窓の記録から計算する（保存しない＝記録を直せば数字も直る）
class Review < ApplicationRecord
  belongs_to :user

  validates :kind, inclusion: { in: ReviewPeriod::KINDS.keys }
  validates :starts_on, presence: true, uniqueness: { scope: %i[user_id kind] }
  validates :word, length: { maximum: 50 }
  validates :summary, length: { maximum: 2000 }
  validates :next_goal, length: { maximum: 1000 }

  # 一言か振り返りを書いた物（新しい期間が上）
  scope :written, -> {
 where.not(word: [ nil, "" ]).or(where.not(summary: [ nil, "" ])).order(starts_on: :desc, kind: :asc) }

  # 期間の並びに合う振り返りを { [kind, starts_on] => 振り返り } で
  def self.index_for(periods)
    where(kind: periods.map(&:kind), starts_on: periods.map(&:starts_on)).index_by { |review|
 [ review.kind, review.starts_on ] }
  end

  # その期間の振り返りを探す。まだなければ、保存前の新しい振り返りを用意する
  def self.for(user, period)
    user.reviews.find_or_initialize_by(kind: period.kind, starts_on: period.starts_on)
  end

  def period
    ReviewPeriod.new(kind, starts_on)
  end
end
