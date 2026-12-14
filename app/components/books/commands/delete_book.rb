module Books
  module Commands
    class DeleteBook
      def call(id)
        return Common::FailedResult.new(id: [ "is currently borrowed" ]) if borrowings_api.book_borrowed?(id)

        Repositories::BookRepository.new.delete(id)
      end

      private

      def borrowings_api
        @borrowings_api ||= Borrowings::Public::Api.new
      end
    end
  end
end
