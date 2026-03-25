require 'rails_helper'

RSpec.describe User, type: :model do
  subject(:user) { build(:user) }

  it { is_expected.to have_one(:profile).dependent(:destroy) }
  it { is_expected.to have_many(:sent_contact_requests).dependent(:destroy) }
  it { is_expected.to have_many(:received_contact_requests).dependent(:destroy) }

  describe "callbacks" do
    it "作成時にプロフィールを自動生成する" do
      created_user = create(:user, email: "foo.bar@example.com")

      expect(created_user.profile).to be_present
      expect(created_user.profile.display_name).to eq("Foo Bar")
    end
  end

  describe "normalization" do
    it "emailをトリムして小文字化する" do
      created_user = create(:user, email: "  Mixed.Case@Example.COM ")

      expect(created_user.email).to eq("mixed.case@example.com")
    end
  end
end
