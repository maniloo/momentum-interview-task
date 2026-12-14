require "rails_helper"

RSpec.describe Borrowings::Queries::ReturnRemindersDue do
  it "returns a due-soon reminder for a borrowing due in 3 days (2026-12-17)" do
    book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    reader = create(:reader, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com")
    borrowing = create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 11, 17),
                                   due_date: Date.new(2026, 12, 17), return_date: nil)

    result = described_class.new.call(Date.new(2026, 12, 14))

    expect(result).to eq([
      Borrowings::Domain::ReturnReminder.new(
        borrowing_id: borrowing.id,
        kind: :due_soon,
        due_date: Date.new(2026, 12, 17),
        book: Books::Domain::Book.new(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem"),
        reader: Readers::Domain::Reader.new(id: reader.id, card_number: "000123", name: "Jan Kowalski",
                                            email: "jan@example.com")
      )
    ])
  end

  it "returns a due-today reminder for a borrowing due today (2026-12-14)" do
    borrowing = create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)

    result = described_class.new.call(Date.new(2026, 12, 14))

    expect(result.map { |reminder| [ reminder.borrowing_id, reminder.kind ] }).to eq([ [ borrowing.id, :due_today ] ])
  end

  it "returns no reminder for a returned borrowing due today" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14),
                       return_date: Date.new(2026, 12, 10))

    expect(described_class.new.call(Date.new(2026, 12, 14))).to eq([])
  end

  it "returns no reminder for a borrowing due in 2 days (2026-12-16)" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 16), due_date: Date.new(2026, 12, 16), return_date: nil)

    expect(described_class.new.call(Date.new(2026, 12, 14))).to eq([])
  end

  it "returns no reminder for a borrowing due in 4 days (2026-12-18)" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 18), due_date: Date.new(2026, 12, 18), return_date: nil)

    expect(described_class.new.call(Date.new(2026, 12, 14))).to eq([])
  end

  it "returns no reminder for an overdue borrowing (due 2026-12-13)" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 13), due_date: Date.new(2026, 12, 13), return_date: nil)

    expect(described_class.new.call(Date.new(2026, 12, 14))).to eq([])
  end

  it "makes one query when there is nothing to remind about" do
    queries = count_queries { described_class.new.call(Date.new(2026, 12, 14)) }

    expect(queries).to eq(1)
  end

  it "makes three queries for one reminder" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)

    queries = count_queries { described_class.new.call(Date.new(2026, 12, 14)) }

    expect(queries).to eq(3)
  end

  it "makes three queries for five reminders" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)
    create(:borrowing, borrow_date: Date.new(2026, 11, 17), due_date: Date.new(2026, 12, 17), return_date: nil)
    create(:borrowing, borrow_date: Date.new(2026, 11, 17), due_date: Date.new(2026, 12, 17), return_date: nil)
    create(:borrowing, borrow_date: Date.new(2026, 11, 17), due_date: Date.new(2026, 12, 17), return_date: nil)

    queries = count_queries { described_class.new.call(Date.new(2026, 12, 14)) }

    expect(queries).to eq(3)
  end
end
