module Borrowings
  module Queries
    class BookBorrowed
      def call(book_id)
        db_model.exists?(book_id: book_id, return_date: nil)
      end

      private

      def db_model
        Models::Borrowing
      end
    end
  end
end
