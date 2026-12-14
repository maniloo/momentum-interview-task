module Readers
  module Queries
    class ReadersByIds
      def call(ids)
        return [] if ids.empty?

        db_model.where(id: ids).map { |record| to_domain(record) }
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= Repositories::ReaderMapper.new
      end

      def db_model
        Models::Reader
      end
    end
  end
end
