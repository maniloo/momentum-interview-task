module Borrowings
  module Queries
    class BookBorrowingHistory
      def call(book_id)
        borrowings = db_model.where(book_id: book_id).order(borrow_date: :desc, id: :desc).map { |record| to_domain(record) }
        readers = readers_api.find_readers(borrowings.map(&:reader_id).uniq).index_by(&:id)

        borrowings.map do |borrowing|
          Domain::BorrowingWithReader.new(
            id: borrowing.id,
            borrow_date: borrowing.borrow_date,
            due_date: borrowing.due_date,
            return_date: borrowing.return_date,
            reader: readers.fetch(borrowing.reader_id)
          )
        end
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= Repositories::BorrowingMapper.new
      end

      def db_model
        Models::Borrowing
      end

      def readers_api
        @readers_api ||= Readers::Public::Api.new
      end
    end
  end
end
