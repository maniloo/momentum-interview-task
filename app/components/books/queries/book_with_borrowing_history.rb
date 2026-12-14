module Books
  module Queries
    class BookWithBorrowingHistory
      def call(id)
        record = db_model.find_by(id: id)
        return unless record

        book = to_domain(record)
        Domain::BookWithBorrowingHistory.new(**book.to_h, borrowings: borrowings_api.book_borrowing_history(book.id))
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
