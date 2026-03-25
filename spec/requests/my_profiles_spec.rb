require "rails_helper"

RSpec.describe "MyProfiles", type: :request do
  describe "PATCH /my_profile" do
    it "ログインユーザー自身のプロフィールを更新する" do
      user = create(:user)
      sign_in user

      patch my_profile_path, params: {
        profile: {
          display_name: "山田 花子",
          occupation: "デザイナー",
          location: "大阪府",
          website: "portfolio.example.com",
          bio: "よろしくお願いします。"
        }
      }

      expect(response).to redirect_to(profiles_path)
      expect(user.profile.reload.display_name).to eq("山田 花子")
      expect(user.profile.occupation).to eq("デザイナー")
    end

    it "不正な値の場合は422で再表示する" do
      user = create(:user)
      sign_in user

      patch my_profile_path, params: { profile: { display_name: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.profile.reload.display_name).not_to eq("")
    end

    it "不正なURLは更新しない" do
      user = create(:user)
      sign_in user

      patch my_profile_path, params: { profile: { website: "https://exa mple.com" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(user.profile.reload.website).not_to eq("https://exa mple.com")
    end
  end
end
