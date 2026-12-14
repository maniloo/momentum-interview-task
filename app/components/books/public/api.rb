module Books
  module Public
    class Api
      def add_book(params)
        Commands::AddBook.new.call(params)
      end

      def delete_book(id)
        Commands::DeleteBook.new.call(id)
      end

      def list_books_with_borrowing_status
        Queries::BooksWithBorrowingStatus.new.call
      end

      def find_book(id)
        Repositories::BookRepository.new.find(id)
      end

      def find_books(ids)
        Queries::BooksByIds.new.call(ids)
      end

      def find_book_with_borrowing_history(id)
        Queries::BookWithBorrowingHistory.new.call(id)
      end
    end
  end
end
