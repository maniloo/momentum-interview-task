require "rails_helper"

RSpec.describe Borrowings::Serializers::BorrowingSerializer do
  it "serializes a borrowing that is not returned" do
    borrowing = Borrowings::Domain::Borrowing.new(id: 7, book_id: 1, reader_id: 3, borrow_date: Date.new(2026, 12, 1),
                                                  due_date: Date.new(2026, 12, 31), return_date: nil)

    json = described_class.new(borrowing).as_json

    expect(json).to eq(id: 7, book_id: 1, reader_id: 3, borrow_date: Date.new(2026, 12, 1),
                       due_date: Date.new(2026, 12, 31), return_date: nil)
  end

  it "serializes a returned borrowing (2026-12-10)" do
    borrowing = Borrowings::Domain::Borrowing.new(id: 7, book_id: 1, reader_id: 3, borrow_date: Date.new(2026, 12, 1),
                                                  due_date: Date.new(2026, 12, 31), return_date: Date.new(2026, 12, 10))

    json = described_class.new(borrowing).as_json

    expect(json[:return_date]).to eq(Date.new(2026, 12, 10))
  end
end
