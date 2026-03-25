require "rails_helper"

RSpec.describe "User updates profile", type: :system do
  it "登録後に自分のプロフィールを更新できる" do
    visit unauthenticated_root_path
    click_link "新規登録する"

    fill_in "メールアドレス", with: "owner@example.com"
    fill_in "パスワード", with: "password123"
    fill_in "パスワード確認", with: "password123"
    click_button "登録する"

    click_link "プロフィール編集"

    fill_in "表示名", with: "山田 花子"
    fill_in "役割", with: "プロダクトマネージャー"
    fill_in "居住地", with: "東京都"
    fill_in "ウェブサイト", with: "hanako.example.com"
    fill_in "自己紹介", with: "ユーザー体験を大切にしています。"
    click_button "更新する"

    expect(page).to have_current_path(profiles_path)

    within("#my-profile") do
      expect(page).to have_content("山田 花子")
      expect(page).to have_content("プロダクトマネージャー")
      expect(page).to have_content("東京都")
      expect(page).to have_link("hanako.example.com", href: "https://hanako.example.com")
      expect(page).to have_content("ユーザー体験を大切にしています。")
    end
  end
end
