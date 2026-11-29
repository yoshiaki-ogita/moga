# 大窓。1人の利用者に A〜H の8つ
class Phase < ApplicationRecord
  # 登録した直後の仮の名前（例：大窓A）。名前の決まりはここ1か所（#186）
  def self.default_name(code)
    "大窓#{code}"
  end

  CODES = %w[A B C D E F G H].freeze

  belongs_to :user
  has_many :windows, -> { order(:number) }, dependent: :destroy

  validates :code, presence: true, inclusion: { in: CODES }, uniqueness: { scope: :user_id }
  validates :name, presence: true, length: { maximum: 30 }
  # 「なぜ そこへ向かうのか」のメモ（#145）。空でもよい
  validates :memo, length: { maximum: 1000 }

  # まだ仮の名前のままか（名前をつけるよう声をかけるため）
  def default_name?
    name == self.class.default_name(code)
  end

  # 大窓の進捗率（#28）＝中の小窓の進捗率の平均。小窓が1つもなければ 0
  def progress_rate
    return 0.0 if windows.empty?

    windows.sum(&:progress_rate) / windows.size
  end

  def progress_percent
    (progress_rate * 100).round
  end

  # 大窓の画面に並べる小窓（#35 Controller から移した）
  # 課題・記録をまとめて読み込んで（#34 N+1対策）、番号 1〜8 で引ける形で返す
  def windows_by_number
    Window.preload_for_progress(windows.to_a)
    windows.index_by(&:number)
  end

  # 小窓を作る画面で、最初に選んでおく番号（#35 Controller から移した）
  # 空いたマスから来た番号が空いていればその番号、だめなら空いている一番小さい番号
  def default_window_number(requested)
    free = free_window_numbers
    free.include?(requested) ? requested : free.first
  end

  # まだ使っていない小窓の番号（1〜8）
  def free_window_numbers
    Window::NUMBERS - windows.pluck(:number)
  end
end
