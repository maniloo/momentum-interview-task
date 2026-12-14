module Borrowings
  module Queries
    class ReturnRemindersDue
      DAYS_BEFORE_DUE_DATE = 3

      def call(date)
        borrowings = db_model.where(return_date: nil, due_date: [ date, date + DAYS_BEFORE_DUE_DATE ])
                             .order(:due_date, :id).map { |record| to_domain(record) }
        books = books_api.find_books(borrowings.map(&:book_id).uniq).index_by(&:id)
        readers = readers_api.find_readers(borrowings.map(&:reader_id).uniq).index_by(&:id)

        borrowings.map do |borrowing|
          Domain::ReturnReminder.new(
            borrowing_id: borrowing.id,
            kind: borrowing.due_date == date ? :due_today : :due_soon,
            due_date: borrowing.due_date,
            book: books.fetch(borrowing.book_id),
            reader: readers.fetch(borrowing.reader_id)
          )
        end
      end

      private

      def to_domain(record)
        mapper.to_domain(record)
      end

      def mapper
        @mapper ||= Repositories::BorrowingMapper.new
      end

      def db_model
        Models::Borrowing
      end

      def books_api
        @books_api ||= Books::Public::Api.new
      end

      def readers_api
        @readers_api ||= Readers::Public::Api.new
      end
    end
  end
end
