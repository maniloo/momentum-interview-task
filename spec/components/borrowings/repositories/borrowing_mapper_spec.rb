require "rails_helper"

RSpec.describe Borrowings::Repositories::BorrowingMapper do
  subject(:mapper) { described_class.new }

  describe "#to_domain" do
    it "maps a borrowing record to a domain borrowing" do
      book = create(:book)
      reader = create(:reader)
      record = create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 1),
                                  due_date: Date.new(2026, 12, 31), return_date: Date.new(2026, 12, 10))

      borrowing = mapper.to_domain(record)

      expect(borrowing).to eq(
        Borrowings::Domain::Borrowing.new(id: record.id, book_id: book.id, reader_id: reader.id,
                                          borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31),
                                          return_date: Date.new(2026, 12, 10))
      )
    end
  end

  describe "#to_db" do
    it "maps a domain borrowing to record attributes without the id" do
      borrowing = Borrowings::Domain::Borrowing.new(id: nil, book_id: 1, reader_id: 2, borrow_date: Date.new(2026, 12, 1),
                                                    due_date: Date.new(2026, 12, 31), return_date: nil)

      attributes = mapper.to_db(borrowing)

      expect(attributes).to eq(book_id: 1, reader_id: 2, borrow_date: Date.new(2026, 12, 1),
                               due_date: Date.new(2026, 12, 31), return_date: nil)
    end
  end
end
