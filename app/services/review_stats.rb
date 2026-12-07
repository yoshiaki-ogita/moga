# 振り返りの数字（成長する記録 段2）の「計算の係」
#   期間の中の轍と小窓の記録から、毎回数える。保存はしない
#   たとえ：月末に家計簿のページをめくって、数を数え直す係
class ReviewStats
  attr_reader :period

  def initialize(user, period)
    @user = user
    @period = period
    @diaries = user.diaries.where(diary_on: period.range).order(:diary_on).to_a
  end

  # 轍を書いた日数と、数える日数（今の期間は今日まで）
  def written_days
    @diaries.size
  end

  def elapsed_days
    period.elapsed_days
  end

  # 書いた日の割合 ○%（数える日が無ければ nil）
  def written_percent
    return nil if elapsed_days.zero?

    [ (written_days * 100.0 / elapsed_days).round, 100 ].min
  end

  # 寝る前の部分（④⑤⑥）まで書いた日数
  def evening_days
    @diaries.count(&:evening_written?)
  end

  # 「今日は全体で？」の a〜e の数 { "a" => 3, ... }
  def overall_grades
    counts = @diaries.filter_map(&:overall_grade).compact_blank.tally
    Diary::GRADES.keys.index_with { |grade| counts.fetch(grade, 0) }
  end

  # 行動予定の ◎○△ の数 { "kept" => 5, ... }
  def outcomes
    @outcomes ||= begin
      counts = DiaryPlan.joins(:diary).where(diaries: { user_id: @user.id, diary_on: period.range })
                        .where.not(outcome: nil).group(:outcome).count
      DiaryPlan::OUTCOMES.keys.index_with { |key| counts.fetch(key, 0) }
    end
  end

  # ◎と○の割合 ○%（実際を付けた予定が無ければ nil）
  def done_percent
    total = outcomes.values.sum
    return nil if total.zero?

    ((outcomes["kept"] + outcomes["shifted"]) * 100.0 / total).round
  end

  # 小窓の記録の数と、やった数・できた数の合計
  def entry_totals
    @entry_totals ||= begin
      scope = @user.entries.where(recorded_on: period.range)
      { count: scope.count, attempted: scope.sum(:attempted_count), achieved: scope.sum(:achieved_count) }
    end
  end

  # できた数 ÷ やった数 ○%
  def achieved_percent
    return nil if entry_totals[:attempted].zero?

    (entry_totals[:achieved] * 100.0 / entry_totals[:attempted]).round
  end

  # この期間の「今日の一言」を古い順に [日付の名前, 一言]（一言集）
  def words
    @diaries.select { |diary| diary.word.present? }.map { |diary| [ diary.date_label, diary.word ] }
  end
end
