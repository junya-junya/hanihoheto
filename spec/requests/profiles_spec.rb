require "rails_helper"

RSpec.describe "Profiles", type: :request do
  describe "GET /profiles" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      get profiles_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "ログイン済みユーザーには一覧画面を返す" do
      user = create(:user, email: "viewer@example.com")
      create(:profile, display_name: "公開ユーザー", user: create(:user, email: "public@example.com"))
      sign_in user

      get profiles_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("公開ユーザー")
      expect(response.body).to include("viewer@example.com")
      expect(response.body).not_to include("public@example.com")
    end
  end
end
