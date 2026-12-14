require "rails_helper"

RSpec.describe Borrowings::Queries::BookBorrowingHistory do
  it "returns the book's borrowings with their readers" do
    book = create(:book)
    reader = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
    borrowing = create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 1),
                                   due_date: Date.new(2026, 12, 31), return_date: Date.new(2026, 12, 10))

    result = described_class.new.call(book.id)

    expect(result).to eq([
      Borrowings::Domain::BorrowingWithReader.new(
        id: borrowing.id,
        borrow_date: Date.new(2026, 12, 1),
        due_date: Date.new(2026, 12, 31),
        return_date: Date.new(2026, 12, 10),
        reader: Readers::Domain::Reader.new(id: reader.id, card_number: "123456", name: "Jan Kowalski",
                                            email: "jan@example.com")
      )
    ])
  end

  it "returns the borrowings newest first" do
    book = create(:book)
    older = create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: Date.new(2026, 11, 20))
    newer = create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: nil)

    result = described_class.new.call(book.id)

    expect(result.map(&:id)).to eq([ newer.id, older.id ])
  end

  it "skips borrowings of other books" do
    book = create(:book)
    create(:borrowing, return_date: nil)

    expect(described_class.new.call(book.id)).to eq([])
  end

  it "returns an empty array when the book has never been borrowed" do
    book = create(:book)

    expect(described_class.new.call(book.id)).to eq([])
  end

  it "makes two queries for one borrowing" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)

    queries = count_queries { described_class.new.call(book.id) }

    expect(queries).to eq(2)
  end

  it "makes two queries for five borrowings by different readers" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 7, 1), return_date: Date.new(2026, 7, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 8, 1), return_date: Date.new(2026, 8, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 9, 1), return_date: Date.new(2026, 9, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 10, 1), return_date: Date.new(2026, 10, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: nil)

    queries = count_queries { described_class.new.call(book.id) }

    expect(queries).to eq(2)
  end
end
