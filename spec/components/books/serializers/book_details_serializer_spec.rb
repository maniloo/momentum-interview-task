require "rails_helper"

RSpec.describe Books::Serializers::BookDetailsSerializer do
  it "serializes a borrowed book with its history and readers" do
    reader = Readers::Domain::Reader.new(id: 3, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com")
    active = Borrowings::Domain::BorrowingWithReader.new(id: 8, borrow_date: Date.new(2026, 12, 1),
                                                         due_date: Date.new(2026, 12, 31), return_date: nil, reader: reader)
    returned = Borrowings::Domain::BorrowingWithReader.new(id: 7, borrow_date: Date.new(2026, 11, 1),
                                                           due_date: Date.new(2026, 12, 1),
                                                           return_date: Date.new(2026, 11, 20), reader: reader)
    book = Books::Domain::BookWithBorrowingHistory.new(id: 1, serial_number: "123456", title: "Solaris",
                                                       author: "Stanisław Lem", borrowings: [ active, returned ])

    json = described_class.new(book).as_json

    expect(json).to eq(
      id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem", status: "borrowed",
      borrowings: [
        { id: 8, borrow_date: Date.new(2026, 12, 1), due_date: Date.new(2026, 12, 31), return_date: nil,
          reader: { id: 3, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com" } },
        { id: 7, borrow_date: Date.new(2026, 11, 1), due_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 11, 20),
          reader: { id: 3, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com" } }
      ]
    )
  end

  it "serializes a book whose borrowings are all returned as available" do
    reader = Readers::Domain::Reader.new(id: 3, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com")
    returned = Borrowings::Domain::BorrowingWithReader.new(id: 7, borrow_date: Date.new(2026, 11, 1),
                                                           due_date: Date.new(2026, 12, 1),
                                                           return_date: Date.new(2026, 11, 20), reader: reader)
    book = Books::Domain::BookWithBorrowingHistory.new(id: 1, serial_number: "123456", title: "Solaris",
                                                       author: "Stanisław Lem", borrowings: [ returned ])

    json = described_class.new(book).as_json

    expect(json[:status]).to eq("available")
  end

  it "serializes a book that has never been borrowed as available with an empty history" do
    book = Books::Domain::BookWithBorrowingHistory.new(id: 1, serial_number: "123456", title: "Solaris",
                                                       author: "Stanisław Lem", borrowings: [])

    json = described_class.new(book).as_json

    expect(json).to eq(id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem",
                       status: "available", borrowings: [])
  end
end
