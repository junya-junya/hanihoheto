require "rails_helper"

RSpec.describe "ContactRequests", type: :request do
  describe "GET /profiles/:profile_id/contact_requests/new" do
    it "未ログイン時はログイン画面へリダイレクトする" do
      profile = create(:profile)

      get new_profile_contact_request_path(profile)

      expect(response).to redirect_to(new_user_session_path)
    end

    it "ログイン済みユーザーでも送信先のメールアドレスは表示しない" do
      sender = create(:user, email: "sender@example.com")
      receiver = create(:user, email: "receiver@example.com")
      sign_in sender

      get new_profile_contact_request_path(receiver.profile)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(receiver.profile.display_name)
      expect(response.body).not_to include(receiver.email)
    end

    it "自分自身のプロフィールには申請画面を開けない" do
      sender = create(:user, email: "sender@example.com")
      sign_in sender

      get new_profile_contact_request_path(sender.profile)

      expect(response).to redirect_to(profiles_path)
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
        .and have_enqueued_mail(ContactRequestMailer, :requested)

      expect(response).to redirect_to(profiles_path)
      expect(ContactRequest.last.sender).to eq(sender)
      expect(ContactRequest.last.receiver).to eq(receiver)
      expect(ContactRequest.last.status).to eq("pending")
      expect(receiver.profile.reload.received_contact_requests_count).to eq(1)
    end

    it "空白メッセージでは 422 で再描画する" do
      sender = create(:user, email: "sender@example.com")
      receiver = create(:user, email: "receiver@example.com")
      sign_in sender

      expect do
        post profile_contact_requests_path(receiver.profile), params: {
          contact_request: {
            message: "   "
          }
        }
      end.not_to change(ContactRequest, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("入力内容を確認してください。")
      expect(response.body).to include("メッセージを入力してください")
      expect(receiver.profile.reload.received_contact_requests_count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end

    it "pending の重複申請は notice を出して作成しない" do
      sender = create(:user, email: "sender@example.com")
      receiver = create(:user, email: "receiver@example.com")
      ContactRequest.submit!(
        sender: sender,
        receiver: receiver,
        message: "最初の申請です。"
      )
      clear_enqueued_jobs
      sign_in sender

      expect do
        post profile_contact_requests_path(receiver.profile), params: {
          contact_request: {
            message: "重複した申請です。"
          }
        }
      end.not_to change(ContactRequest, :count)

      expect(response).to redirect_to(profiles_path)
      expect(flash[:notice]).to eq("すでにコンタクト申請を送っています。")
      expect(receiver.profile.reload.received_contact_requests_count).to eq(1)
      expect(enqueued_jobs).to be_empty
    end

    it "自分自身への申請は作成しない" do
      sender = create(:user, email: "sender@example.com")
      sign_in sender

      expect do
        post profile_contact_requests_path(sender.profile), params: {
          contact_request: {
            message: "自分宛てです。"
          }
        }
      end.not_to change(ContactRequest, :count)

      expect(response).to redirect_to(profiles_path)
      expect(sender.profile.reload.received_contact_requests_count).to eq(0)
      expect(enqueued_jobs).to be_empty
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
      expect(response.body).not_to include(sender.email)
    end
  end

  describe "PATCH /contact_requests/:id/approve" do
    it "受信者が申請を承認できる" do
      receiver = create(:user, email: "receiver@example.com")
      sender = create(:user, email: "sender@example.com")
      contact_request = create(:contact_request, sender: sender, receiver: receiver, status: "pending")
      clear_enqueued_jobs
      sign_in receiver

      expect { patch approve_contact_request_path(contact_request) }
        .to have_enqueued_mail(ContactRequestMailer, :approved)

      expect(response).to redirect_to(received_contact_requests_path)
      expect(contact_request.reload.status).to eq("approved")
      expect(receiver.profile.reload.approved_contact_requests_count).to eq(1)
    end

    it "承認済み申請を再承認しても状態は変わらない" do
      receiver = create(:user, email: "receiver@example.com")
      sender = create(:user, email: "sender@example.com")
      contact_request = create(:contact_request, sender: sender, receiver: receiver, status: "approved")
      sign_in receiver

      patch approve_contact_request_path(contact_request)

      expect(response).to redirect_to(received_contact_requests_path)
      expect(flash[:notice]).to eq("この申請はすでに承認済みです。")
      expect(contact_request.reload.status).to eq("approved")
      expect(receiver.profile.reload.approved_contact_requests_count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end
  end
end
