module Books
  module Commands
    class DeleteBook
      def call(id)
        Repositories::BookRepository.new.delete(id)
      end
    end
  end
end
