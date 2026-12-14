require "rails_helper"

RSpec.describe Books::Commands::DeleteBook do
  it "deletes the book and returns it" do
    book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    result = described_class.new.call(book.id)

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to have_attributes(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    expect(Books::Models::Book.exists?(book.id)).to be(false)
  end

  it "returns a not found error and deletes nothing when the book does not exist" do
    create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    result = described_class.new.call(0)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.not_found)
    expect(Books::Models::Book.count).to eq(1)
  end

  it "returns an error and deletes nothing when the book is currently borrowed" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)

    result = described_class.new.call(book.id)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.invalid(id: [ "is currently borrowed" ]))
    expect(Books::Models::Book.exists?(book.id)).to be(true)
    expect(Borrowings::Models::Borrowing.where(book_id: book.id).count).to eq(1)
  end

  it "deletes the book together with its history when all borrowings are returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

    result = described_class.new.call(book.id)

    expect(result).to be_a(Common::SuccessResult)
    expect(Books::Models::Book.exists?(book.id)).to be(false)
    expect(Borrowings::Models::Borrowing.where(book_id: book.id).count).to eq(0)
  end
end
