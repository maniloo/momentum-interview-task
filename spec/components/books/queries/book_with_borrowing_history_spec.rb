require "rails_helper"

RSpec.describe Books::Queries::BookWithBorrowingHistory do
  it "returns the book with its borrowing history" do
    book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    reader = create(:reader)
    borrowing = create(:borrowing, book_id: book.id, reader_id: reader.id, return_date: nil)

    result = described_class.new.call(book.id)

    expect(result).to be_a(Books::Domain::BookWithBorrowingHistory)
    expect(result).to have_attributes(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    expect(result.borrowings.map(&:id)).to eq([ borrowing.id ])
    expect(result.borrowings.first.reader).to have_attributes(id: reader.id)
  end

  it "returns the book with an empty history when it has never been borrowed" do
    book = create(:book)

    result = described_class.new.call(book.id)

    expect(result.borrowings).to eq([])
  end

  it "returns nil when the book does not exist" do
    expect(described_class.new.call(0)).to be_nil
  end

  it "makes three queries for one borrowing" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)

    queries = count_queries { described_class.new.call(book.id) }

    expect(queries).to eq(3)
  end

  it "makes three queries for five borrowings by different readers" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 7, 1), return_date: Date.new(2026, 7, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 8, 1), return_date: Date.new(2026, 8, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 9, 1), return_date: Date.new(2026, 9, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 10, 1), return_date: Date.new(2026, 10, 10))
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: nil)

    queries = count_queries { described_class.new.call(book.id) }

    expect(queries).to eq(3)
  end

  it "makes two queries when the book has never been borrowed" do
    book = create(:book)

    queries = count_queries { described_class.new.call(book.id) }

    expect(queries).to eq(2)
  end

  it "makes one query when the book does not exist" do
    queries = count_queries { described_class.new.call(0) }

    expect(queries).to eq(1)
  end
end
