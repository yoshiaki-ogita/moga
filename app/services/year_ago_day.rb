# 「1年前の今日」（成長する記録 段1）の「集める係」
#   轍の1日の画面の下に、ちょうど1年前の同じ日の轍と、小窓に書いた記録を並べる
#   表（データベース）は増やさず、見るたびに今ある記録から探す
#   たとえ：手書きの10年日記で、同じページの1年前の段を読み返すこと
#   うるう日（2月29日）の1年後は、2月28日の画面に出す（Date#prev_year の決まり）
class YearAgoDay
  attr_reader :date, :diary, :entries

  def initialize(user, date)
    @date = date.prev_year
    @diary = user.diaries.includes(diary_plans: { window: :phase }).find_by(diary_on: @date)
    @entries = user.entries.includes(window: :phase).where(recorded_on: @date)
                   .sort_by { |entry| [ entry.window.phase.code, entry.window.number, entry.id ] }
  end

  # 「2025年12月7日（日）」のような日付
  def date_label
    "#{date.strftime('%Y年%-m月%-d日')}（#{%w[日 月 火 水 木 金 土][date.wday]}）"
  end

  # 1年前の今日に、何も書いていない（轍も記録もない）
  def empty?
    diary.nil? && entries.empty?
  end

  # 1年前の④の評価のうち、付けていたものだけ [項目名, "a 良い！", コメント]
  def grades
    return [] if diary.nil?

    Diary::REVIEW_ITEMS.filter_map do |item, label|
      grade = diary[:"#{item}_grade"]
      next if grade.blank?

      [ label, "#{grade} #{Diary::GRADES[grade]}", diary[:"#{item}_comment"] ]
    end
  end

  # 1年前の⑤⑥のうち、書いていたものだけ
  def redos
    return [] if diary.nil?

    Diary::REDO_FIELDS.map { |field| diary[field] }.compact_blank
  end

  def confidences
    return [] if diary.nil?

    Diary::CONFIDENCE_ITEMS.filter_map { |field, label| [ label, diary[field] ] if diary[field].present? }
  end
end
