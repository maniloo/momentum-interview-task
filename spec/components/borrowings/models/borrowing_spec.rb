require "rails_helper"

RSpec.describe Borrowings::Models::Borrowing do
  it "is valid with a book, reader, borrow date and due date" do
    book = create(:book)
    reader = create(:reader)
    borrowing = build(:borrowing, book_id: book.id, reader_id: reader.id,
                                  borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31))

    expect(borrowing).to be_valid
  end

  it "is invalid without a book" do
    borrowing = build(:borrowing, book_id: nil)

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:book_id]).to include("can't be blank")
  end

  it "is invalid without a reader" do
    borrowing = build(:borrowing, reader_id: nil)

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:reader_id]).to include("can't be blank")
  end

  it "is invalid without a borrow date" do
    borrowing = build(:borrowing, borrow_date: nil, due_date: Date.new(2026, 12, 31))

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:borrow_date]).to include("can't be blank")
  end

  it "is invalid without a due date" do
    borrowing = build(:borrowing, due_date: nil)

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:due_date]).to include("can't be blank")
  end

  it "is invalid with a due date on the borrow date (2026-12-01)" do
    borrowing = build(:borrowing, borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 1))

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:due_date]).to include("must be greater than 2026-12-01")
  end

  it "is valid with a return date on the borrow date (2026-12-01)" do
    borrowing = build(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 1))

    expect(borrowing).to be_valid
  end

  it "is invalid with a return date before the borrow date (2026-11-30)" do
    borrowing = build(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 11, 30))

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:return_date]).to include("must be greater than or equal to 2026-12-01")
  end

  it "is invalid when the book is already borrowed and not returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, return_date: nil)
    borrowing = build(:borrowing, book_id: book.id, return_date: nil)

    expect(borrowing).not_to be_valid
    expect(borrowing.errors[:book_id]).to include("is already borrowed")
  end

  it "is valid when the book's previous borrowing has been returned" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: Date.new(2026, 11, 20))
    borrowing = build(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: nil)

    expect(borrowing).to be_valid
  end

  it "is valid as a returned borrowing while the book is borrowed by someone else" do
    book = create(:book)
    create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: nil)
    borrowing = build(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 11, 1), return_date: Date.new(2026, 11, 20))

    expect(borrowing).to be_valid
  end
end
