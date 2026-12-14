module Borrowings
  module Public
    class Api
      def borrow_book(params)
        Commands::BorrowBook.new.call(params)
      end

      def return_book(id)
        Commands::ReturnBook.new.call(id)
      end
    end
  end
end
