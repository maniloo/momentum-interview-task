module Books
  module Repositories
    class BookRepository
      def create(book)
        record = Models::Book.create!(to_db(book))
        Common::SuccessResult.new(to_domain(record))
      rescue ActiveRecord::RecordInvalid => e
        Common::FailedResult.new(e.record.errors.to_hash)
      end

      def delete(id)
        record = Models::Book.find_by(id: id)
        return Common::FailedResult.new(:not_found) unless record

        record.destroy!
        Common::SuccessResult.new(to_domain(record))
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def to_db(book)
        mapper.to_db(book)
      end

      def mapper
        @mapper ||= BookMapper.new
      end
    end
  end
end
