# 総括（成長する記録 段4）：半年・1年・3年・5年・10年ごとに、期間の記録をまとめた文章を残す
#   大窓F（私の現在・過去・未来）に並べる「結論の置き場」。文章は Claude などに書いてもらって貼る
class CreateSummaries < ActiveRecord::Migration[8.1]
  def change
    create_table :summaries do |t|
      t.references :user, null: false, foreign_key: true
      t.string :span, null: false
      t.date :ends_on, null: false
      t.text :body, null: false
      t.timestamps
    end
    add_index :summaries, %i[user_id span ends_on], unique: true
  end
end
