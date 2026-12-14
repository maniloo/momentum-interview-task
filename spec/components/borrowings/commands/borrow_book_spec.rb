require "rails_helper"

RSpec.describe Borrowings::Commands::BorrowBook do
  it "borrows the book today with the due date 30 days later (2026-12-14 → 2027-01-13)" do
    book = create(:book)
    reader = create(:reader)

    result = travel_to(Date.new(2026, 12, 14)) { described_class.new.call(book_id: book.id, reader_id: reader.id) }

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to have_attributes(book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 14),
                                           due_date: Date.new(2027, 1, 13), return_date: nil)
    expect(Borrowings::Models::Borrowing.exists?(book_id: book.id, reader_id: reader.id, return_date: nil)).to be(true)
  end

  it "returns an error and borrows nothing when the book does not exist" do
    reader = create(:reader)

    result = described_class.new.call(book_id: 0, reader_id: reader.id)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.invalid(book_id: [ "does not exist" ]))
    expect(Borrowings::Models::Borrowing.count).to eq(0)
  end

  it "returns an error and borrows nothing when the reader does not exist" do
    book = create(:book)

    result = described_class.new.call(book_id: book.id, reader_id: 0)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.invalid(reader_id: [ "does not exist" ]))
    expect(Borrowings::Models::Borrowing.count).to eq(0)
  end

  it "returns an error and borrows nothing when the book is already borrowed" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)
    reader = create(:reader)

    result = described_class.new.call(book_id: book.id, reader_id: reader.id)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.invalid(book_id: [ "is already borrowed" ]))
    expect(Borrowings::Models::Borrowing.count).to eq(1)
  end

  it "borrows the book again once the previous borrowing is returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: Date.new(2026, 11, 20))
    reader = create(:reader)

    result = travel_to(Date.new(2026, 12, 14)) { described_class.new.call(book_id: book.id, reader_id: reader.id) }

    expect(result).to be_a(Common::SuccessResult)
    expect(Borrowings::Models::Borrowing.where(book_id: book.id).count).to eq(2)
  end
end
