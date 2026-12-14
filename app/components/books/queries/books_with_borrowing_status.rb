module Books
  module Queries
    class BooksWithBorrowingStatus
      def call
        books = db_model.order(:created_at, :id).map { |record| to_domain(record) }
        borrowed_book_ids = borrowings_api.borrowed_book_ids(books.map(&:id))

        books.map do |book|
          Domain::BookWithBorrowingStatus.new(**book.to_h, borrowed: borrowed_book_ids.include?(book.id))
        end
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= Repositories::BookMapper.new
      end

      def db_model
        Models::Book
      end

      def borrowings_api
        @borrowings_api ||= Borrowings::Public::Api.new
      end
    end
  end
end
