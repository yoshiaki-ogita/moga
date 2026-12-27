# 家族が見るだけの入口（2026-12-28）
#   family_view_token      … 家族用の住所（/family/この文字）。おぎでんさんが家族用パスワードを決めた時に作る
#   family_password_digest … MOGA の家族用パスワード（bcrypt でハッシュ化。元の文字は保存しない）
class AddFamilyViewToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :family_view_token, :string
    add_column :users, :family_password_digest, :string
    add_index :users, :family_view_token, unique: true
  end
end
