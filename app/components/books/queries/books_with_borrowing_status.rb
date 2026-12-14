module Books
  module Queries
    class BooksWithBorrowingStatus
      def call
        records = db_model.order(:created_at, :id).to_a
        borrowed_book_ids = borrowings_api.borrowed_book_ids(records.map(&:id))

        records.map do |record|
          Domain::BookWithBorrowingStatus.new(
            id: record.id,
            serial_number: record.serial_number,
            title: record.title,
            author: record.author,
            borrowed: borrowed_book_ids.include?(record.id)
          )
        end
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
