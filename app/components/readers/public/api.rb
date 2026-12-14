module Readers
  module Public
    class Api
      def find_reader(id)
        Repositories::ReaderRepository.new.find(id)
      end

      def find_readers(ids)
        Queries::ReadersByIds.new.call(ids)
      end
    end
  end
end
