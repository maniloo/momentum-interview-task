module Books
  module Queries
    class BookWithBorrowingHistory
      def call(id)
        record = db_model.find_by(id: id)
        return unless record

        Domain::BookWithBorrowingHistory.new(
          id: record.id,
          serial_number: record.serial_number,
          title: record.title,
          author: record.author,
          borrowings: borrowings_api.book_borrowing_history(record.id)
        )
      end

      private

      def db_model
        Models::Book
      end

      def borrowings_api
        @borrowings_api ||= Borrowings::Public::Api.new
      end
    end
  end
end
