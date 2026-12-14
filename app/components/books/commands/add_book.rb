module Books
  module Commands
    class AddBook
      def call(params)
        validation = Schemas::AddBookSchema.call(params)
        return Common::FailedResult.new(validation.errors.to_h) if validation.failure?

        attributes = validation.to_h
        if Queries::SerialNumberTaken.new.call(attributes[:serial_number])
          return Common::FailedResult.new(serial_number: [ "is already taken" ])
        end

        Repositories::BookRepository.new.create(Domain::Book.new(id: nil, **attributes))
      end
    end
  end
end
