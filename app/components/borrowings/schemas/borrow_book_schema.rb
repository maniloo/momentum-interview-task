module Borrowings
  module Schemas
    BorrowBookSchema = Dry::Schema.Params do
      required(:book_id).filled(:integer, gt?: 0)
      required(:reader_id).filled(:integer, gt?: 0)
    end
  end
end
