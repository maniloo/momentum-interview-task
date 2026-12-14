module Books
  module Repositories
    class BookRepository
      def create(book)
        record = db_model.create!(to_db(book))
        Common::SuccessResult.new(to_domain(record))
      rescue ActiveRecord::RecordInvalid => e
        Common::FailedResult.new(Common::Error.invalid(e.record.errors.to_hash))
      end

      def find(id)
        record = db_model.find_by(id: id)
        to_domain(record) if record
      end

      def delete(id)
        record = db_model.find_by(id: id)
        return Common::FailedResult.new(Common::Error.not_found) unless record

        record.destroy!
        Common::SuccessResult.new(to_domain(record))
      end

      private

      def db_model
        Models::Book
      end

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
