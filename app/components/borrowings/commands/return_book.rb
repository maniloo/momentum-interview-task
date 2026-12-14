module Borrowings
  module Commands
    class ReturnBook
      def call(id)
        repository = Repositories::BorrowingRepository.new
        borrowing = repository.find(id)
        return Common::FailedResult.new(:not_found) unless borrowing
        return Common::FailedResult.new(id: [ "is already returned" ]) if borrowing.returned?

        repository.update(borrowing.with(return_date: Date.current))
      end
    end
  end
end
