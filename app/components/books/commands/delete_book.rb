module Books
  module Commands
    class DeleteBook
      def call(id)
        if borrowings_api.book_borrowed?(id)
          return Common::FailedResult.new(Common::Error.invalid(id: [ "is currently borrowed" ]))
        end

        Repositories::BookRepository.new.delete(id)
      end

      private

      def borrowings_api
        @borrowings_api ||= Borrowings::Public::Api.new
      end
    end
  end
end
