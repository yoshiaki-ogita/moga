require "rails_helper"
require Rails.root.join("db/migrate/20261130000100_rename_default_phase_names")

# 仮の名前「局面A」のまま登録していた人の大窓を「大窓A」に直す（#186）
RSpec.describe RenameDefaultPhaseNames do
  let(:user) { create(:user) }

  it "仮の名前のままの大窓だけを直し、自分でつけた名前には触らない" do
    user.phases.find_by(code: "A").update!(name: "局面A")
    user.phases.find_by(code: "B").update!(name: "地域防災")

    ActiveRecord::Migration.suppress_messages { described_class.new.up }

    expect(user.phases.find_by(code: "A").name).to eq("大窓A")
    expect(user.phases.find_by(code: "B").name).to eq("地域防災")
  end
end
