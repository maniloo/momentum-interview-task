module Borrowings
  module Commands
    class BorrowBook
      BORROWING_PERIOD_DAYS = 30

      def call(attributes)
        book_id = attributes[:book_id]
        reader_id = attributes[:reader_id]

        return failure(book_id: [ "does not exist" ]) if books_api.find_book(book_id).nil?
        return failure(reader_id: [ "does not exist" ]) if readers_api.find_reader(reader_id).nil?
        return failure(book_id: [ "is already borrowed" ]) if Queries::BookBorrowed.new.call(book_id)

        borrow_date = Date.current
        borrowing = Domain::Borrowing.new(
          id: nil,
          book_id: book_id,
          reader_id: reader_id,
          borrow_date: borrow_date,
          due_date: borrow_date + BORROWING_PERIOD_DAYS,
          return_date: nil
        )
        Repositories::BorrowingRepository.new.create(borrowing)
      end

      private

      def failure(details)
        Common::FailedResult.new(Common::Error.invalid(details))
      end

      def books_api
        @books_api ||= Books::Public::Api.new
      end

      def readers_api
        @readers_api ||= Readers::Public::Api.new
      end
    end
  end
end
