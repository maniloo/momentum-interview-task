module Readers
  module Queries
    class ReadersByIds
      def call(ids)
        return [] if ids.empty?

        db_model.where(id: ids).map do |record|
          Domain::Reader.new(
            id: record.id,
            card_number: record.card_number,
            name: record.name,
            email: record.email
          )
        end
      end

      private

      def db_model
        Models::Reader
      end
    end
  end
end
