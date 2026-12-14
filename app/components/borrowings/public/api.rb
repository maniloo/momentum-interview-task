module Borrowings
  module Public
    class Api
      def borrow_book(params)
        Commands::BorrowBook.new.call(params)
      end

      def return_book(id)
        Commands::ReturnBook.new.call(id)
      end

      def book_borrowed?(book_id)
        Queries::BookBorrowed.new.call(book_id)
      end

      def borrowed_book_ids(book_ids)
        Queries::BorrowedBookIds.new.call(book_ids)
      end

      def book_borrowing_history(book_id)
        Queries::BookBorrowingHistory.new.call(book_id)
      end
    end
  end
end
