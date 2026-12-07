# 「この期間の記録を書き出す」（成長する記録 段3）の「書き写す係」
#   期間の中の轍・小窓の記録・済んだ課題・振り返りを、1つのふつうの文章（テキスト）にまとめる
#   この文章を Claude などの AI に渡せば、期間の総括を書いてもらえる。息子さんたちが読んでも分かる形
#   たとえ：10年日記の何ページかを、清書して1冊の冊子に綴じること
class RecordExport
  # 1度に書き出せるのは10年まで（それより長いと文章が大きくなりすぎる）
  MAX_DAYS = 3660
  RULE = "────────────────────".freeze

  def initialize(user, from, to)
    @user = user
    @from = from
    @to = to
  end

  def self.valid_range?(from, to)
    from <= to && (to - from).to_i < MAX_DAYS
  end

  def filename
    "MOGA_記録_#{@from.iso8601}_#{@to.iso8601}.txt"
  end

  def to_text
    [ header, mandala_section, reviews_section, diaries_section, entries_section, plans_section, footer ]
      .compact.join("\n\n")
  end

  private

  def range
    @from..@to
  end

  def header
    <<~TEXT.chomp
      曼荼羅アート64 MOGA　記録の書き出し
      期間：#{@from.strftime('%Y年%-m月%-d日')}〜#{@to.strftime('%Y年%-m月%-d日')}（#{(@to - @from).to_i + 1}日間）
      書き出した日：#{Date.current.strftime('%Y年%-m月%-d日')}
      #{RULE}
      ※ 総括を頼むときの例：この文章を AI に渡し、「この期間の私を、1000字くらいで総括してください」と頼みます。
    TEXT
  end

  # 大窓と小窓の名前（どの記録がどの窓かを読む人に分かるように）
  def mandala_section
    lines = [ "■ 私の曼荼羅（大窓と小窓）" ]
    @user.phases.includes(:windows).order(:code).each { |phase| lines.concat(phase_lines(phase)) }
    lines.join("\n")
  end

  def phase_lines(phase)
    [ "#{phase.code} #{phase.name}", labeled("　なぜ", phase.memo) ] +
      phase.windows.map { |window| "　#{window_name(window)}" }
  end

  # 期間の中で書いた振り返り（週・月・四半期・半年・1年）
  def reviews_section
    blocks = @user.reviews.where(starts_on: range).order(:starts_on, :kind).filter_map { |review| review_lines(review) }
    return if blocks.empty?

    ([ "■ 振り返り" ] + blocks).join("\n")
  end

  def review_lines(review)
    body = [ labeled("　一言", review.word), labeled("　振り返り", review.summary),
             labeled("　次の期間へ", review.next_goal) ].compact
    return if body.empty?

    ([ "【#{review.period.kind_label}】#{review.period.label}" ] + body).join("\n")
  end

  def diaries_section
    diaries = @user.diaries.includes(diary_plans: { window: :phase }).where(diary_on: range).order(:diary_on)
    return "■ わたしの轍\n（この期間の轍はありません）" if diaries.empty?

    ([ "■ わたしの轍（#{diaries.size}日）" ] + diaries.map { |diary| diary_text(diary) }).join("\n\n")
  end

  def diary_text(diary)
    lines = [ "◇ #{diary.diary_on.year}年#{diary.date_label}", labeled("今日の一言", diary.word),
              labeled("今日必ずやること", diary.must_do) ]
    lines += diary.sorted_plans.map { |plan| "行動予定：#{plan_text(plan)}" }
    (lines + grade_lines(diary) + evening_lines(diary)).compact.join("\n")
  end

  # ⑤やり直せるなら・⑥自信を育てた出来事
  def evening_lines(diary)
    Diary::REDO_FIELDS.map { |field| labeled("やり直せるなら", diary[field]) } +
      Diary::CONFIDENCE_ITEMS.map { |field, label| "#{label} #{diary[field]}" if diary[field].present? }
  end

  def grade_lines(diary)
    Diary::REVIEW_ITEMS.filter_map do |item, label|
      grade = diary[:"#{item}_grade"]
      "評価 #{label}：#{grade} #{Diary::GRADES[grade]} #{diary[:"#{item}_comment"]}".rstrip if grade.present?
    end
  end

  def plan_text(plan)
    [ plan.time_label, "#{plan.window_code} #{plan.window.title}", plan.memo.presence,
      DiaryPlan::OUTCOMES[plan.outcome] ].compact.join("　")
  end

  def entries_section
    entries = @user.entries.includes(window: :phase).where(recorded_on: range).reorder(:recorded_on, :id)
    return if entries.empty?

    ([ "■ 小窓の記録（#{entries.size}件）" ] + entries.map { |entry| entry_text(entry) }).join("\n")
  end

  def entry_text(entry)
    title = "「#{entry.title}」" if entry.title.present?
    head = [ day(entry.recorded_on), window_name(entry.window), title, counts(entry) ]
    [ head.compact.join("　"), ("　#{entry.body}" if entry.body.present?) ].compact.join("\n")
  end

  # 達成率型の小窓だけ、やった数・できた数を書く
  def counts(entry)
    "やった数 #{entry.attempted_count}・できた数 #{entry.achieved_count}" if entry.window.achievement_rate?
  end

  def plans_section
    done_range = @from.in_time_zone...(@to + 1).in_time_zone
    plans = @user.plans.includes(window: :phase).where(done_at: done_range).reorder(:done_at)
    return if plans.empty?

    ([ "■ 済んだ課題（#{plans.size}件）" ] + plans.map { |plan| plan_done_text(plan) }).join("\n")
  end

  def plan_done_text(plan)
    "#{day(plan.done_at)}　#{window_name(plan.window)}　#{plan.title}"
  end

  # 「見出し：中身」（中身が空なら nil＝書かない）
  def labeled(label, value)
    "#{label}：#{value}" if value.present?
  end

  def window_name(window)
    "#{window.phase.code}#{window.number} #{window.title}"
  end

  def day(date_or_time)
    date_or_time.strftime("%Y年%-m月%-d日")
  end

  def footer
    "#{RULE}\n（MOGA から書き出した記録です）"
  end
end
