FactoryBot.define do
  factory :profile do
    association :user
    sequence(:display_name) { |n| "ユーザー#{n}" }
    bio { "ものづくりが好きです。" }
    location { "東京都" }
    website { "example.com" }
    occupation { "エンジニア" }

    initialize_with { user.profile || user.build_profile }
  end
end
