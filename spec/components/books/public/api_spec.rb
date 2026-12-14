require "rails_helper"

RSpec.describe Books::Public::Api do
  subject(:api) { described_class.new }

  describe "#add_book" do
    it "adds the book and returns it" do
      result = api.add_book(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Books::Domain::Book)
      expect(result.data).to have_attributes(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end

    it "returns errors when the book cannot be added (serial number 123456 taken)" do
      create(:book, serial_number: "123456", title: "Dune", author: "Frank Herbert")

      result = api.add_book(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.invalid(serial_number: [ "is already taken" ]))
    end
  end

  describe "#delete_book" do
    it "deletes the book and returns it" do
      book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = api.delete_book(book.id)

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Books::Domain::Book)
      expect(result.data).to have_attributes(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end

    it "returns a not found error when the book does not exist" do
      result = api.delete_book(0)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.not_found)
    end
  end

  describe "#find_book" do
    it "returns the book" do
      book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = api.find_book(book.id)

      expect(result).to be_a(Books::Domain::Book)
      expect(result).to have_attributes(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end

    it "returns nil when the book does not exist" do
      expect(api.find_book(0)).to be_nil
    end
  end

  describe "#list_books_with_borrowing_status" do
    it "returns all books with their borrowing status" do
      available_book = create(:book, created_at: Time.zone.local(2026, 12, 1))
      borrowed_book = create(:book, created_at: Time.zone.local(2026, 12, 2))
      create(:borrowing, book_id: borrowed_book.id, return_date: nil)

      result = api.list_books_with_borrowing_status

      expect(result).to all(be_a(Books::Domain::BookWithBorrowingStatus))
      expect(result.map { |book| [ book.id, book.borrowed ] }).to eq([ [ available_book.id, false ], [ borrowed_book.id, true ] ])
    end
  end

  describe "#find_book_with_borrowing_history" do
    it "returns the book with its borrowing history" do
      book = create(:book)
      borrowing = create(:borrowing, book_id: book.id, return_date: nil)

      result = api.find_book_with_borrowing_history(book.id)

      expect(result).to be_a(Books::Domain::BookWithBorrowingHistory)
      expect(result.id).to eq(book.id)
      expect(result.borrowings.map(&:id)).to eq([ borrowing.id ])
    end

    it "returns nil when the book does not exist" do
      expect(api.find_book_with_borrowing_history(0)).to be_nil
    end
  end

  describe "#find_books" do
    it "returns the books with the given ids" do
      book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = api.find_books([ book.id ])

      expect(result).to eq([
        Books::Domain::Book.new(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      ])
    end
  end
end
