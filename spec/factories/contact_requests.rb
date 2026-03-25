FactoryBot.define do
  factory :contact_request do
    association :sender, factory: :user
    association :receiver, factory: :user
    message { "一度お話ししたいです。" }
    status { "pending" }
  end
end
