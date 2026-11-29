require "rails_helper"

RSpec.describe "Home（曼荼羅）", type: :request do
  let(:user) { create(:user, name: "moga太郎", email: "taro@example.com", password: "password123") }

  before do
    post login_path, params: { email: user.email, password: "password123" }
  end

  it "真ん中に本人の名前、まわりに大窓 A〜H が並ぶ" do
    get home_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("moga太郎")
    Phase::CODES.each { |code| expect(response.body).to include("大窓#{code}") }
  end

  it "登録したばかりの人には、大窓の名前の例が3種類出て、「局面」の言葉は出ない（#186 SPF のご意見）" do
    get home_path
    expect(response.body).to include("目標を達成するため", "日々の生活を守るため", "何か特定のことに取り組むため")
    expect(response.body).not_to include("局面")
  end

  it "#12 より前に登録した人（大窓がない人）にも、Home を開くと大窓ができる" do
    user.phases.destroy_all
    get home_path
    expect(user.phases.count).to eq(8)
  end

  it "大窓を押すと、その大窓の画面へ進む" do
    phase = user.phases.find_by(code: "A")
    get phase_path(phase)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("A 大窓A")
    expect(response.body).to include("ここにあなたの夢の名前をつけましょう。", "目標を達成するため")
    expect(response.body).not_to include("局面")
  end

  it "名前をつけた大窓の画面には、名前の例は出ない" do
    phase = user.phases.find_by(code: "A")
    phase.update!(name: "社労士受験合格")
    get phase_path(phase)
    expect(response.body).not_to include("ここにあなたの夢の名前をつけましょう。", "目標を達成するため")
  end

  it "他人の大窓の画面は開けない" do
    other_phase = create(:user).phases.first
    get phase_path(other_phase)
    expect(response).to have_http_status(:not_found)
  end
end
