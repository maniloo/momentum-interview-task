module Books
  module Domain
    BookWithBorrowingStatus = Data.define(:id, :serial_number, :title, :author, :borrowed)
  end
end
