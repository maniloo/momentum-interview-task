module Books
  module Public
    class Api
      def add_book(params)
        Commands::AddBook.new.call(params)
      end

      def delete_book(id)
        Commands::DeleteBook.new.call(id)
      end

      def find_book(id)
        Repositories::BookRepository.new.find(id)
      end
    end
  end
end
