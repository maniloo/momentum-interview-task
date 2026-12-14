module Borrowings
  module Serializers
    class BorrowingSerializer
      def initialize(borrowing)
        @borrowing = borrowing
      end

      def as_json
        {
          id: @borrowing.id,
          book_id: @borrowing.book_id,
          reader_id: @borrowing.reader_id,
          borrow_date: @borrowing.borrow_date,
          due_date: @borrowing.due_date,
          return_date: @borrowing.return_date
        }
      end
    end
  end
end
