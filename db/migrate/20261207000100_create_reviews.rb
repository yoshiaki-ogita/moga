# 振り返り（成長する記録 段2）：週・月・四半期・半年・1年ごとに、あなたが書く言葉だけを残す
#   数字（書いた日数・評価・◎○△・記録の数）は保存せず、毎回、轍と小窓の記録から計算する
class CreateReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.string :kind, null: false
      t.date :starts_on, null: false
      t.string :word
      t.text :summary
      t.text :next_goal
      t.timestamps
    end
    add_index :reviews, %i[user_id kind starts_on], unique: true
  end
end
