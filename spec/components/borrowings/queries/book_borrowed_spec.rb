require "rails_helper"

RSpec.describe Borrowings::Queries::BookBorrowed do
  it "returns true when the book has a borrowing that is not returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)

    expect(described_class.new.call(book.id)).to be(true)
  end

  it "returns false when all of the book's borrowings are returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

    expect(described_class.new.call(book.id)).to be(false)
  end

  it "returns false when the book has never been borrowed" do
    book = create(:book)

    expect(described_class.new.call(book.id)).to be(false)
  end
end
