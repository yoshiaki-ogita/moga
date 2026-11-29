# 大窓の仮の名前「局面A」〜「局面H」を「大窓A」〜「大窓H」に直す（#186、SPF のご意見）。
# 利用者が自分でつけた名前には触らない（仮の名前のままの大窓だけ）
class RenameDefaultPhaseNames < ActiveRecord::Migration[8.1]
  def up
    execute "UPDATE phases SET name = '大窓' || code WHERE name = '局面' || code"
  end

  def down
    execute "UPDATE phases SET name = '局面' || code WHERE name = '大窓' || code"
  end
end
