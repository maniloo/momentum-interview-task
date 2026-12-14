module Borrowings
  module Domain
    ReturnReminder = Data.define(:borrowing_id, :kind, :due_date, :book, :reader)
  end
end
