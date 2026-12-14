module Readers
  module Repositories
    class ReaderRepository
      def find(id)
        record = db_model.find_by(id: id)
        to_domain(record) if record
      end

      private

      def db_model
        Models::Reader
      end

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= ReaderMapper.new
      end
    end
  end
end
