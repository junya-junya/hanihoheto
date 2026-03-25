require "rails_helper"

RSpec.describe "ContactRequests", type: :request do
  describe "GET /profiles/:profile_id/contact_requests/new" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      profile = create(:profile)

      get new_profile_contact_request_path(profile)

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "POST /profiles/:profile_id/contact_requests" do
    it "ログインユーザーが他ユーザーへ申請できる" do
      sender = create(:user, email: "sender@example.com")
      receiver = create(:user, email: "receiver@example.com")
      sign_in sender

      expect do
        post profile_contact_requests_path(receiver.profile), params: {
          contact_request: {
            message: "一度お話ししたいです。"
          }
        }
      end.to change(ContactRequest, :count).by(1)

      expect(response).to redirect_to(profiles_path)
      expect(ContactRequest.last.sender).to eq(sender)
      expect(ContactRequest.last.receiver).to eq(receiver)
      expect(ContactRequest.last.status).to eq("pending")
    end
  end

  describe "GET /contact_requests/received" do
    it "ログイン済みユーザーには受信一覧画面を返す" do
      receiver = create(:user, email: "receiver@example.com")
      sender = create(:user, email: "sender@example.com")
      create(:contact_request, sender: sender, receiver: receiver, message: "ぜひご相談したいです。")
      sign_in receiver

      get received_contact_requests_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("ぜひご相談したいです。")
      expect(response.body).to include(sender.profile.display_name)
    end
  end

  describe "PATCH /contact_requests/:id/approve" do
    it "受信者が申請を承認できる" do
      receiver = create(:user, email: "receiver@example.com")
      sender = create(:user, email: "sender@example.com")
      contact_request = create(:contact_request, sender: sender, receiver: receiver, status: "pending")
      sign_in receiver

      patch approve_contact_request_path(contact_request)

      expect(response).to redirect_to(received_contact_requests_path)
      expect(contact_request.reload.status).to eq("approved")
    end
  end
end
