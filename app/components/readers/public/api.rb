module Readers
  module Public
    class Api
      def find_reader(id)
        Repositories::ReaderRepository.new.find(id)
      end
    end
  end
end
