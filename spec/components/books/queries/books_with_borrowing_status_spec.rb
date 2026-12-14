require "rails_helper"

RSpec.describe Books::Queries::BooksWithBorrowingStatus do
  it "returns every book with its borrowing status" do
    available_book = create(:book, serial_number: "111111", title: "Solaris", author: "Stanisław Lem",
                                   created_at: Time.zone.local(2026, 12, 1))
    borrowed_book = create(:book, serial_number: "222222", title: "Dune", author: "Frank Herbert",
                                  created_at: Time.zone.local(2026, 12, 2))
    create(:borrowing, book_id: borrowed_book.id, return_date: nil)

    result = described_class.new.call

    expect(result).to eq([
      Books::Domain::BookWithBorrowingStatus.new(id: available_book.id, serial_number: "111111", title: "Solaris",
                                                 author: "Stanisław Lem", borrowed: false),
      Books::Domain::BookWithBorrowingStatus.new(id: borrowed_book.id, serial_number: "222222", title: "Dune",
                                                 author: "Frank Herbert", borrowed: true)
    ])
  end

  it "returns a book as not borrowed once its borrowing is returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

    result = described_class.new.call

    expect(result.map(&:borrowed)).to eq([ false ])
  end

  it "returns books ordered by creation time, oldest first" do
    newer = create(:book, created_at: Time.zone.local(2026, 12, 2))
    older = create(:book, created_at: Time.zone.local(2026, 12, 1))

    result = described_class.new.call

    expect(result.map(&:id)).to eq([ older.id, newer.id ])
  end

  it "returns an empty array when there are no books" do
    expect(described_class.new.call).to eq([])
  end

  it "makes two queries for one borrowed book" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)

    queries = count_queries { described_class.new.call }

    expect(queries).to eq(2)
  end

  it "makes two queries for five borrowed books" do
    create(:borrowing, return_date: nil)
    create(:borrowing, return_date: nil)
    create(:borrowing, return_date: nil)
    create(:borrowing, return_date: nil)
    create(:borrowing, return_date: nil)

    queries = count_queries { described_class.new.call }

    expect(queries).to eq(2)
  end
end
