module Borrowings
  module Queries
    class BorrowedBookIds
      def call(book_ids)
        return Set.new if book_ids.empty?

        db_model.where(book_id: book_ids, return_date: nil).pluck(:book_id).to_set
      end

      private

      def db_model
        Models::Borrowing
      end
    end
  end
end
