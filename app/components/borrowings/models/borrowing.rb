module Borrowings
  module Models
    class Borrowing < ApplicationRecord
      validates :book_id, presence: true
      validates :reader_id, presence: true
      validates :borrow_date, presence: true
      validates :due_date, presence: true, comparison: { greater_than: :borrow_date }, if: :borrow_date
      validates :return_date, comparison: { greater_than_or_equal_to: :borrow_date }, allow_nil: true, if: :borrow_date
      validates :book_id, uniqueness: { conditions: -> { where(return_date: nil) }, message: "is already borrowed" },
                          if: -> { return_date.nil? }
    end
  end
end
