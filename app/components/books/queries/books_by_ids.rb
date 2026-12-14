module Books
  module Queries
    class BooksByIds
      def call(ids)
        return [] if ids.empty?

        db_model.where(id: ids).map do |record|
          Domain::Book.new(
            id: record.id,
            serial_number: record.serial_number,
            title: record.title,
            author: record.author
          )
        end
      end

      private

      def db_model
        Models::Book
      end
    end
  end
end
