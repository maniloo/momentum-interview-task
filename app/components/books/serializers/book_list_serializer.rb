module Books
  module Serializers
    class BookListSerializer
      def initialize(books)
        @books = books
      end

      def as_json
        @books.map { |book| serialize(book) }
      end

      private

      def serialize(book)
        {
          id: book.id,
          serial_number: book.serial_number,
          title: book.title,
          author: book.author,
          status: book.borrowed ? "borrowed" : "available"
        }
      end
    end
  end
end
