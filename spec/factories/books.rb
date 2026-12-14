FactoryBot.define do
  factory :book, class: "Books::Models::Book" do
    sequence(:serial_number) { |n| format("%06d", n) }
    title { "The Master and Margarita" }
    author { "Mikhail Bulgakov" }
  end
end
