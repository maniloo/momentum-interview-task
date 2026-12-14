module Borrowings
  module Domain
    BorrowingWithReader = Data.define(:id, :borrow_date, :due_date, :return_date, :reader)
  end
end
