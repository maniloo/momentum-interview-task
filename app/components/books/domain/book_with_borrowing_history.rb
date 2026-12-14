module Books
  module Domain
    BookWithBorrowingHistory = Data.define(:id, :serial_number, :title, :author, :borrowings)
  end
end
