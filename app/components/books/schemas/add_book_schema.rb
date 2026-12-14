module Books
  module Schemas
    AddBookSchema = Dry::Schema.Params do
      required(:serial_number).filled(:string, format?: /\A\d{6}\z/)
      required(:title).filled(:string)
      required(:author).filled(:string)
    end
  end
end
