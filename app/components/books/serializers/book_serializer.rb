module Books
  module Serializers
    class BookSerializer
      def initialize(book)
        @book = book
      end

      def as_json
        {
          id: @book.id,
          serial_number: @book.serial_number,
          title: @book.title,
          author: @book.author
        }
      end
    end
  end
end
