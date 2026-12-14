FactoryBot.define do
  factory :borrowing, class: "Borrowings::Models::Borrowing" do
    book_id { FactoryBot.create(:book).id }
    reader_id { FactoryBot.create(:reader).id }
    borrow_date { Date.new(2026, 12, 1) }
    due_date { borrow_date + 30 }
    return_date { nil }
  end
end
