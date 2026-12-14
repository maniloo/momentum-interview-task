module Borrowings
  module Repositories
    class BorrowingMapper
      def to_domain(record)
        Domain::Borrowing.new(
          id: record.id,
          book_id: record.book_id,
          reader_id: record.reader_id,
          borrow_date: record.borrow_date,
          due_date: record.due_date,
          return_date: record.return_date
        )
      end

      def to_db(borrowing)
        {
          book_id: borrowing.book_id,
          reader_id: borrowing.reader_id,
          borrow_date: borrowing.borrow_date,
          due_date: borrowing.due_date,
          return_date: borrowing.return_date
        }
      end
    end
  end
end
