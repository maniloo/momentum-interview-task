require "rails_helper"

RSpec.describe Borrowings::Public::Api do
  subject(:api) { described_class.new }

  describe "#borrow_book" do
    it "borrows the book and returns the borrowing" do
      book = create(:book)
      reader = create(:reader)

      result = travel_to(Date.new(2026, 12, 14)) { api.borrow_book(book_id: book.id, reader_id: reader.id) }

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Borrowings::Domain::Borrowing)
      expect(result.data).to have_attributes(book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 14),
                                             due_date: Date.new(2027, 1, 13), return_date: nil)
    end

    it "returns errors when the book cannot be borrowed (already borrowed)" do
      book = create(:book)
      create(:borrowing, book_id: book.id, return_date: nil)
      reader = create(:reader)

      result = api.borrow_book(book_id: book.id, reader_id: reader.id)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.invalid(book_id: [ "is already borrowed" ]))
    end
  end

  describe "#return_book" do
    it "returns the book and returns the borrowing" do
      record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: nil)

      result = travel_to(Date.new(2026, 12, 14)) { api.return_book(record.id) }

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to have_attributes(id: record.id, return_date: Date.new(2026, 12, 14))
    end

    it "returns a not found error when the borrowing does not exist" do
      result = api.return_book(0)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.not_found)
    end
  end

  describe "#book_borrowed?" do
    it "returns true when the book is borrowed and not returned" do
      book = create(:book)
      create(:borrowing, book_id: book.id, return_date: nil)

      expect(api.book_borrowed?(book.id)).to be(true)
    end

    it "returns false when the book is not borrowed" do
      book = create(:book)
      create(:borrowing, book_id: book.id, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

      expect(api.book_borrowed?(book.id)).to be(false)
    end
  end

  describe "#borrowed_book_ids" do
    it "returns the ids of the given books that are currently borrowed" do
      borrowed_book = create(:book)
      create(:borrowing, book_id: borrowed_book.id, return_date: nil)
      available_book = create(:book)

      expect(api.borrowed_book_ids([ borrowed_book.id, available_book.id ])).to eq(Set[borrowed_book.id])
    end
  end

  describe "#book_borrowing_history" do
    it "returns the book's borrowings with their readers" do
      book = create(:book)
      reader = create(:reader)
      borrowing = create(:borrowing, book_id: book.id, reader_id: reader.id, return_date: nil)

      result = api.book_borrowing_history(book.id)

      expect(result).to all(be_a(Borrowings::Domain::BorrowingWithReader))
      expect(result.map(&:id)).to eq([ borrowing.id ])
      expect(result.first.reader).to have_attributes(id: reader.id)
    end
  end

  describe "#send_return_reminders" do
    it "sends the reminders due on the given date and returns their number" do
      create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)

      result = nil
      expect { result = api.send_return_reminders(Date.new(2026, 12, 14)) }
        .to have_enqueued_mail(Borrowings::Mailers::ReturnReminderMailer, :due_today)
      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to eq(1)
    end
  end
end
