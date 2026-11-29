module MandalaHelper
  # この％より濃いマスは、字を白にして読みやすくする
  DARK_FROM = 60

  # 小窓の配列の決まり（#117、2026-11-15 作者の決定）。
  # どの大窓でも、窓6＝テーマの核、窓8＝1〜7を結ぶ糸（シナプス）
  WINDOW_ROLES = { 6 => "核", 8 => "シナプス" }.freeze
  WINDOW_ROLE_RULE = "窓6＝このテーマの核　窓8＝シナプス（1〜7を結ぶ糸）".freeze

  # 大窓の名前の例（#186、SPF でいただいたご意見の3分類）。
  # Home の「最初の一歩」・大窓の画面・名前を直す画面の3か所で、ここ1か所の言葉を使う
  PHASE_NAME_EXAMPLES = [
    [ "目標を達成するため", "資格取得、マラソン完走" ],
    [ "日々の生活を守るため", "健康、家計、家族" ],
    [ "何か特定のことに取り組むため", "地域の防災、美術、学び直し" ]
  ].freeze

  # 名前を直す画面の欄の下に置く、1行にまとめた例
  def phase_name_examples_line
    "例：" + PHASE_NAME_EXAMPLES.map { |purpose, names| "#{purpose}（#{names}）" }.join("／")
  end

  # マスに小さく添える役割の言葉。役割のない窓は nil
  def window_role(number)
    WINDOW_ROLES[number]
  end

  # 曼荼羅のマスの class（#30）。濃さそのものは CSS の --pct で決める
  def mandala_cell_class(percent)
    classes = [ "mandala__cell", "mandala__cell--shaded" ]
    classes << "mandala__cell--dark" if percent >= DARK_FROM
    classes.join(" ")
  end
end
