module Books
  module Queries
    class SerialNumberTaken
      def call(serial_number)
        Models::Book.exists?(serial_number: serial_number)
      end
    end
  end
end
