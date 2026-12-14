module Borrowings
  module Queries
    class BookBorrowingHistory
      def call(book_id)
        records = db_model.where(book_id: book_id).order(borrow_date: :desc, id: :desc).to_a
        readers = readers_api.find_readers(records.map(&:reader_id).uniq).index_by(&:id)

        records.map do |record|
          Domain::BorrowingWithReader.new(
            id: record.id,
            borrow_date: record.borrow_date,
            due_date: record.due_date,
            return_date: record.return_date,
            reader: readers.fetch(record.reader_id)
          )
        end
      end

      private

      def db_model
        Models::Borrowing
      end

      def readers_api
        @readers_api ||= Readers::Public::Api.new
      end
    end
  end
end
