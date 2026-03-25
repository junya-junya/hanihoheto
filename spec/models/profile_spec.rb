require 'rails_helper'

RSpec.describe Profile, type: :model do
  subject(:profile) { build(:profile) }

  it { is_expected.to belong_to(:user) }
  it { is_expected.to validate_presence_of(:display_name) }
  it { is_expected.to validate_length_of(:display_name).is_at_most(50) }
  it { is_expected.to validate_length_of(:bio).is_at_most(300) }
  it { is_expected.to validate_length_of(:location).is_at_most(80) }
  it { is_expected.to validate_length_of(:occupation).is_at_most(80) }
  it { is_expected.to validate_length_of(:website).is_at_most(255) }

  describe ".directory_for" do
    it "対象ユーザー自身を除いたプロフィールを表示名順で返す" do
      current_user = create(:user, email: "viewer@example.com")
      current_user.profile.update!(display_name: "自分")
      later = create(:profile, display_name: "Bravo User")
      earlier = create(:profile, display_name: "Alpha User")

      profiles = described_class.directory_for(current_user)

      expect(profiles).to eq([earlier, later])
      expect(profiles).not_to include(current_user.profile)
    end
  end

  describe "#website_url" do
    it "schemeがない場合はhttpsを補う" do
      profile.website = "example.com"

      expect(profile.website_url).to eq("https://example.com")
    end

    it "http scheme は大文字小文字を区別せずそのまま使う" do
      profile.website = "HTTP://example.com"

      expect(profile.website_url).to eq("HTTP://example.com")
    end
  end

  describe "website validation" do
    it "前後の空白を除去する" do
      profile.website = "  example.com  "
      profile.valid?

      expect(profile.website).to eq("example.com")
    end

    it "不正なURLは無効になる" do
      profile.website = "https://exa mple.com"

      expect(profile).not_to be_valid
      expect(profile.errors[:website]).to include("は有効なURLを入力してください")
    end
  end

  describe "uniqueness" do
    it "1ユーザー1プロフィールに制限する" do
      existing_user = create(:user)
      duplicate_profile = described_class.new(user: existing_user, display_name: "重複プロフィール")

      expect(duplicate_profile).not_to be_valid
      expect(duplicate_profile.errors[:user_id]).to be_present
    end
  end
end
