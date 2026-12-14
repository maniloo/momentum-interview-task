module Borrowings
  module Schemas
    ReturnBookSchema = Dry::Schema.Params do
      required(:id).filled(:integer, gt?: 0)
    end
  end
end
