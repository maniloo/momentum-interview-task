module Borrowings
  module Domain
    Borrowing = Data.define(:id, :book_id, :reader_id, :borrow_date, :due_date, :return_date) do
      def returned?
        !return_date.nil?
      end
    end
  end
end
