module Books
  module Models
    class Book < ApplicationRecord
      SERIAL_NUMBER_FORMAT = /\A\d{6}\z/

      validates :serial_number, presence: true,
                                format: { with: SERIAL_NUMBER_FORMAT, message: "must be a six-digit number" },
                                uniqueness: true
      validates :title, presence: true
      validates :author, presence: true
    end
  end
end
