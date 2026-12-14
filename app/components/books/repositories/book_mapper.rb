module Books
  module Repositories
    class BookMapper
      def to_domain(record)
        Domain::Book.new(
          id: record.id,
          serial_number: record.serial_number,
          title: record.title,
          author: record.author
        )
      end

      def to_db(book)
        {
          serial_number: book.serial_number,
          title: book.title,
          author: book.author
        }
      end
    end
  end
end
