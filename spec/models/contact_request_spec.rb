require "rails_helper"

RSpec.describe ContactRequest, type: :model do
  let(:sender) { create(:user, email: "sender@example.com") }
  let(:receiver) { create(:user, email: "receiver@example.com") }

  describe "validation" do
    it "送信者・送信先・メッセージ・ステータスがあれば有効" do
      contact_request = described_class.new(
        sender: sender,
        receiver: receiver,
        message: "よろしくお願いします。",
        status: "pending"
      )

      expect(contact_request).to be_valid
    end

    it "空白メッセージを無効にする" do
      contact_request = described_class.new(
        sender: sender,
        receiver: receiver,
        message: "   ",
        status: "pending"
      )

      expect(contact_request).to be_invalid
      expect(contact_request.errors[:message]).to include("を入力してください")
    end

    it "不正な status を無効にする" do
      contact_request = described_class.new(
        sender: sender,
        receiver: receiver,
        message: "よろしくお願いします。",
        status: "rejected"
      )

      expect(contact_request).to be_invalid
      expect(contact_request.errors[:status]).to include("は一覧にありません")
    end

    it "自分自身への申請を無効にする" do
      contact_request = described_class.new(
        sender: sender,
        receiver: sender,
        message: "よろしくお願いします。",
        status: "pending"
      )

      expect(contact_request).to be_invalid
      expect(contact_request.errors[:receiver]).to include("には自分自身を指定できません")
    end

    it "pending の重複申請を無効にする" do
      described_class.submit!(
        sender: sender,
        receiver: receiver,
        message: "最初の申請です。"
      )

      duplicate_request = described_class.new(
        sender: sender,
        receiver: receiver,
        message: "重複した申請です。",
        status: "pending"
      )

      expect(duplicate_request).to be_invalid
      expect(duplicate_request.errors[:base]).to include("すでにコンタクト申請を送っています。")
    end
  end

  describe ".submit!" do
    it "pending の申請を作成し受信件数を増やして通知を enqueue する" do
      contact_request = nil

      expect do
        contact_request = described_class.submit!(
          sender: sender,
          receiver: receiver,
          message: "よろしくお願いします。"
        )
      end.to change(described_class, :count).by(1)
        .and have_enqueued_mail(ContactRequestMailer, :requested)

      expect(contact_request).to be_persisted
      expect(contact_request).to be_pending
      expect(receiver.profile.reload.received_contact_requests_count).to eq(1)
    end

    it "空白メッセージでは保存せず通知もしない" do
      expect do
        described_class.submit!(
          sender: sender,
          receiver: receiver,
          message: "   "
        )
      end.to raise_error(ActiveRecord::RecordInvalid)

      expect(receiver.profile.reload.received_contact_requests_count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end

    it "pending の重複申請では専用例外を返す" do
      described_class.submit!(
        sender: sender,
        receiver: receiver,
        message: "最初の申請です。"
      )
      clear_enqueued_jobs

      expect do
        described_class.submit!(
          sender: sender,
          receiver: receiver,
          message: "重複した申請です。"
        )
      end.to raise_error(described_class::DuplicatePendingRequestError, "すでにコンタクト申請を送っています。")

      expect(receiver.profile.reload.received_contact_requests_count).to eq(1)
      expect(enqueued_jobs).to be_empty
    end
  end

  describe "#approve!" do
    it "承認して承認件数を増やし通知を enqueue する" do
      contact_request = described_class.submit!(
        sender: sender,
        receiver: receiver,
        message: "よろしくお願いします。"
      )
      clear_enqueued_jobs

      expect { contact_request.approve! }.to have_enqueued_mail(ContactRequestMailer, :approved)

      expect(contact_request.reload).to be_approved
      expect(receiver.profile.reload.approved_contact_requests_count).to eq(1)
    end

    it "承認済みの申請は再承認できない" do
      contact_request = create(:contact_request, sender: sender, receiver: receiver, status: "approved")

      expect { contact_request.approve! }.to raise_error(described_class::AlreadyApprovedError, "この申請はすでに承認済みです。")

      expect(receiver.profile.reload.approved_contact_requests_count).to eq(0)
      expect(enqueued_jobs).to be_empty
    end
  end
end
