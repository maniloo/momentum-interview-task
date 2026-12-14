require "rails_helper"

RSpec.describe Borrowings::Repositories::BorrowingRepository do
  describe "#create" do
    it "persists the borrowing and returns it with an id" do
      book = create(:book)
      reader = create(:reader)
      borrowing = Borrowings::Domain::Borrowing.new(id: nil, book_id: book.id, reader_id: reader.id,
                                                    borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                                    return_date: nil)

      result = described_class.new.create(borrowing)

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Borrowings::Domain::Borrowing)
      expect(result.data.id).to be_present
      expect(Borrowings::Models::Borrowing.find(result.data.id))
        .to have_attributes(book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 1),
                            due_date: Date.new(2026, 12, 31), return_date: nil)
    end

    it "returns a failed result when the book is already borrowed" do
      book = create(:book)
      create(:borrowing, book_id: book.id, return_date: nil)
      reader = create(:reader)
      borrowing = Borrowings::Domain::Borrowing.new(id: nil, book_id: book.id, reader_id: reader.id,
                                                    borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                                    return_date: nil)

      result = described_class.new.create(borrowing)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.invalid(book_id: [ "is already borrowed" ]))
      expect(Borrowings::Models::Borrowing.count).to eq(1)
    end
  end

  describe "#find" do
    it "returns the borrowing" do
      record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31), return_date: nil)

      borrowing = described_class.new.find(record.id)

      expect(borrowing).to be_a(Borrowings::Domain::Borrowing)
      expect(borrowing).to have_attributes(id: record.id, book_id: record.book_id, reader_id: record.reader_id,
                                             borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                             return_date: nil)
    end

    it "returns nil when the borrowing does not exist" do
      expect(described_class.new.find(0)).to be_nil
    end
  end

  describe "#update" do
    it "persists the changes and returns the borrowing" do
      record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31), return_date: nil)
      borrowing = Borrowings::Domain::Borrowing.new(id: record.id, book_id: record.book_id, reader_id: record.reader_id,
                                                    borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                                    return_date: Date.new(2026, 12, 10))

      result = described_class.new.update(borrowing)

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to have_attributes(id: record.id, return_date: Date.new(2026, 12, 10))
      expect(record.reload.return_date).to eq(Date.new(2026, 12, 10))
    end

    it "returns a failed result when the record is invalid" do
      record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31), return_date: nil)
      borrowing = Borrowings::Domain::Borrowing.new(id: record.id, book_id: record.book_id, reader_id: record.reader_id,
                                                    borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                                    return_date: Date.new(2026, 11, 30))

      result = described_class.new.update(borrowing)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.invalid(return_date: [ "must be greater than or equal to 2026-12-01" ]))
      expect(record.reload.return_date).to be_nil
    end

    it "returns a not found error when the borrowing does not exist" do
      borrowing = Borrowings::Domain::Borrowing.new(id: 0, book_id: 1, reader_id: 1, borrow_date: Date.new(2026, 12, 1),
                                                    due_date: Date.new(2026, 12, 31), return_date: Date.new(2026, 12, 10))

      result = described_class.new.update(borrowing)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.not_found)
    end
  end
end
