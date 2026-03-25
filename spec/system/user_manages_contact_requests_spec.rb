require "rails_helper"

RSpec.describe "User manages contact requests", type: :system do
  it "プロフィール一覧から申請し、受信者が承認できる" do
    sender = create(:user, email: "sender@example.com")
    receiver = create(:user, email: "receiver@example.com")
    sender.profile.update!(display_name: "送信ユーザー")
    receiver.profile.update!(display_name: "受信ユーザー")

    visit new_user_session_path
    fill_in "メールアドレス", with: "sender@example.com"
    fill_in "パスワード", with: "password123"
    click_button "ログインする"

    within("[data-testid='directory-list']") do
      click_link "コンタクト申請を送る", href: new_profile_contact_request_path(receiver.profile)
    end

    fill_in "メッセージ", with: "ぜひ一度お話ししたいです。"
    click_button "送信する"

    expect(page).to have_current_path(profiles_path)
    expect(page).to have_content("コンタクト申請を送りました")

    click_button "ログアウト"

    visit new_user_session_path
    fill_in "メールアドレス", with: "receiver@example.com"
    fill_in "パスワード", with: "password123"
    click_button "ログインする"

    click_link "受信申請"

    expect(page).to have_content("ぜひ一度お話ししたいです。")
    expect(page).to have_content("送信ユーザー")

    click_button "承認する"

    expect(page).to have_current_path(received_contact_requests_path)
    expect(page).to have_content("承認しました")
    expect(page).to have_content("承認済み")
  end
end
