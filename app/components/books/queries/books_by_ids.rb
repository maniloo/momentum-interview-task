module Books
  module Queries
    class BooksByIds
      def call(ids)
        return [] if ids.empty?

        db_model.where(id: ids).map { |record| to_domain(record) }
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= Repositories::BookMapper.new
      end

      def db_model
        Models::Book
      end
    end
  end
end
