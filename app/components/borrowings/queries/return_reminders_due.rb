module Borrowings
  module Queries
    class ReturnRemindersDue
      DAYS_BEFORE_DUE_DATE = 3

      def call(date)
        records = db_model.where(return_date: nil, due_date: [ date, date + DAYS_BEFORE_DUE_DATE ])
                          .order(:due_date, :id).to_a
        books = books_api.find_books(records.map(&:book_id).uniq).index_by(&:id)
        readers = readers_api.find_readers(records.map(&:reader_id).uniq).index_by(&:id)

        records.map do |record|
          Domain::ReturnReminder.new(
            borrowing_id: record.id,
            kind: record.due_date == date ? :due_today : :due_soon,
            due_date: record.due_date,
            book: books.fetch(record.book_id),
            reader: readers.fetch(record.reader_id)
          )
        end
      end

      private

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
