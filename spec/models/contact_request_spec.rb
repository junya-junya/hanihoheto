require "rails_helper"

RSpec.describe ContactRequest, type: :model do
  let(:sender) { create(:user, email: "sender@example.com") }
  let(:receiver) { create(:user, email: "receiver@example.com") }

  it "pending の申請を保存できる" do
    contact_request = described_class.create!(
      sender: sender,
      receiver: receiver,
      message: "よろしくお願いします。",
      status: "pending"
    )

    expect(contact_request).to be_persisted
  end

  it "自分自身への申請は DB 制約で拒否する" do
    expect do
      described_class.create!(
        sender: sender,
        receiver: sender,
        message: "よろしくお願いします。",
        status: "pending"
      )
    end.to raise_error(ActiveRecord::StatementInvalid)
  end

  it "空白だけのメッセージは DB 制約で拒否する" do
    expect do
      described_class.create!(
        sender: sender,
        receiver: receiver,
        message: "   ",
        status: "pending"
      )
    end.to raise_error(ActiveRecord::StatementInvalid)
  end

  it "不正な status は DB 制約で拒否する" do
    expect do
      described_class.create!(
        sender: sender,
        receiver: receiver,
        message: "よろしくお願いします。",
        status: "rejected"
      )
    end.to raise_error(ActiveRecord::StatementInvalid)
  end

  it "pending の重複申請は DB 制約で拒否する" do
    described_class.create!(
      sender: sender,
      receiver: receiver,
      message: "最初の申請です。",
      status: "pending"
    )

    expect do
      described_class.create!(
        sender: sender,
        receiver: receiver,
        message: "重複した申請です。",
        status: "pending"
      )
    end.to raise_error(ActiveRecord::RecordNotUnique)
  end
end
