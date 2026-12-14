module Books
  module Schemas
    DeleteBookSchema = Dry::Schema.Params do
      required(:id).filled(:integer, gt?: 0)
    end
  end
end
