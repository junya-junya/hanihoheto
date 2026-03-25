require "rails_helper"

RSpec.describe "User views profile directory", type: :system do
  it "自分以外のプロフィール一覧を確認できる" do
    current_user = create(:user, email: "viewer@example.com")
    current_user.profile.update!(display_name: "自分のプロフィール")
    create(:profile, display_name: "佐藤 次郎", occupation: "エンジニア")
    create(:profile, display_name: "田中 花子", occupation: "デザイナー")

    visit new_user_session_path
    fill_in "メールアドレス", with: "viewer@example.com"
    fill_in "パスワード", with: "password123"
    click_button "ログインする"

    within("#my-profile") do
      expect(page).to have_content("自分のプロフィール")
    end

    within("[data-testid='directory-list']") do
      expect(page).to have_content("佐藤 次郎")
      expect(page).to have_content("田中 花子")
      expect(page).not_to have_content("自分のプロフィール")
    end
  end
end
