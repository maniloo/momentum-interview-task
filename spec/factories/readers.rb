FactoryBot.define do
  factory :reader, class: "Readers::Models::Reader" do
    sequence(:card_number) { |n| format("%06d", n) }
    name { "Jan Kowalski" }
    sequence(:email) { |n| "reader#{n}@example.com" }
  end
end
