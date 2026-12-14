module Readers
  module Repositories
    class ReaderMapper
      def to_domain(record)
        Domain::Reader.new(
          id: record.id,
          card_number: record.card_number,
          name: record.name,
          email: record.email
        )
      end

      def to_db(reader)
        {
          card_number: reader.card_number,
          name: reader.name,
          email: reader.email
        }
      end
    end
  end
end
