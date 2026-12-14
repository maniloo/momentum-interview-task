module Borrowings
  module Repositories
    class BorrowingRepository
      def create(borrowing)
        record = db_model.create!(to_db(borrowing))
        Common::SuccessResult.new(to_domain(record))
      rescue ActiveRecord::RecordInvalid => e
        Common::FailedResult.new(Common::Error.invalid(e.record.errors.to_hash))
      rescue ActiveRecord::RecordNotUnique
        Common::FailedResult.new(Common::Error.invalid(book_id: [ "is already borrowed" ]))
      end

      def find(id)
        record = db_model.find_by(id: id)
        to_domain(record) if record
      end

      def update(borrowing)
        record = db_model.find_by(id: borrowing.id)
        return Common::FailedResult.new(Common::Error.not_found) unless record

        record.update!(to_db(borrowing))
        Common::SuccessResult.new(to_domain(record))
      rescue ActiveRecord::RecordInvalid => e
        Common::FailedResult.new(Common::Error.invalid(e.record.errors.to_hash))
      end

      private

      def db_model
        Models::Borrowing
      end

      def to_domain(record)
        mapper.to_domain(record)
      end

      def to_db(borrowing)
        mapper.to_db(borrowing)
      end

      def mapper
        @mapper ||= BorrowingMapper.new
      end
    end
  end
end
