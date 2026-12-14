require "rails_helper"

RSpec.describe Borrowings::Domain::Borrowing do
  describe "#returned?" do
    it "is false without a return date" do
      borrowing = described_class.new(id: 1, book_id: 1, reader_id: 1, borrow_date: Date.new(2026, 12, 1),
                                      due_date: Date.new(2026, 12, 31), return_date: nil)

      expect(borrowing.returned?).to be(false)
    end

    it "is true with a return date (2026-12-10)" do
      borrowing = described_class.new(id: 1, book_id: 1, reader_id: 1, borrow_date: Date.new(2026, 12, 1),
                                      due_date: Date.new(2026, 12, 31), return_date: Date.new(2026, 12, 10))

      expect(borrowing.returned?).to be(true)
    end
  end
end
