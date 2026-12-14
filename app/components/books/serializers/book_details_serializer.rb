module Books
  module Serializers
    class BookDetailsSerializer
      def initialize(book)
        @book = book
      end

      def as_json
        {
          id: @book.id,
          serial_number: @book.serial_number,
          title: @book.title,
          author: @book.author,
          status: borrowed? ? "borrowed" : "available",
          borrowings: @book.borrowings.map { |borrowing| serialize_borrowing(borrowing) }
        }
      end

      private

      def borrowed?
        @book.borrowings.any? { |borrowing| borrowing.return_date.nil? }
      end

      def serialize_borrowing(borrowing)
        {
          id: borrowing.id,
          borrow_date: borrowing.borrow_date,
          due_date: borrowing.due_date,
          return_date: borrowing.return_date,
          reader: serialize_reader(borrowing.reader)
        }
      end

      def serialize_reader(reader)
        {
          id: reader.id,
          card_number: reader.card_number,
          name: reader.name,
          email: reader.email
        }
      end
    end
  end
end
