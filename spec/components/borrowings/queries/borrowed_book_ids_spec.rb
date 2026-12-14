require "rails_helper"

RSpec.describe Borrowings::Queries::BorrowedBookIds do
  it "returns the ids of the given books that are borrowed and not returned" do
    borrowed_book = create(:book)
    create(:borrowing, book_id: borrowed_book.id, return_date: nil)
    returned_book = create(:book)
    create(:borrowing, book_id: returned_book.id, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))
    never_borrowed_book = create(:book)

    result = described_class.new.call([ borrowed_book.id, returned_book.id, never_borrowed_book.id ])

    expect(result).to eq(Set[borrowed_book.id])
  end

  it "skips borrowed books that are not in the given ids" do
    borrowed_book = create(:book)
    create(:borrowing, book_id: borrowed_book.id, return_date: nil)
    other_book = create(:book)

    result = described_class.new.call([ other_book.id ])

    expect(result).to eq(Set.new)
  end

  it "returns an empty set without querying the database for no ids" do
    queries = count_queries { expect(described_class.new.call([])).to eq(Set.new) }

    expect(queries).to eq(0)
  end
end
