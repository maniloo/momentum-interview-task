module Books
  module Commands
    class AddBook
      def call(attributes)
        if Queries::SerialNumberTaken.new.call(attributes[:serial_number])
          return Common::FailedResult.new(Common::Error.invalid(serial_number: [ "is already taken" ]))
        end

        book = Domain::Book.new(
          id: nil,
          serial_number: attributes[:serial_number],
          title: attributes[:title],
          author: attributes[:author]
        )
        Repositories::BookRepository.new.create(book)
      end
    end
  end
end
