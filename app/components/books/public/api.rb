module Books
  module Public
    class Api
      def add_book(params)
        Commands::AddBook.new.call(params)
      end
    end
  end
end
