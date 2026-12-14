module Books
  module Queries
    class SerialNumberTaken
      def call(serial_number)
        db_model.exists?(serial_number: serial_number)
      end

      private

      def db_model
        Models::Book
      end
    end
  end
end
