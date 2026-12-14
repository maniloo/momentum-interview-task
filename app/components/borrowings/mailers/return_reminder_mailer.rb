module Borrowings
  module Mailers
    class ReturnReminderMailer < ApplicationMailer
      before_action :assign_params

      def due_soon
        mail(to: params[:email], subject: %(Reminder: "#{@book_title}" is due in 3 days))
      end

      def due_today
        mail(to: params[:email], subject: %(Reminder: "#{@book_title}" is due today))
      end

      private

      def assign_params
        @reader_name = params[:reader_name]
        @book_title = params[:book_title]
        @book_author = params[:book_author]
        @due_date = params[:due_date]
      end
    end
  end
end
