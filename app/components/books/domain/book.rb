module Books
  module Domain
    Book = Data.define(:id, :serial_number, :title, :author)
  end
end
