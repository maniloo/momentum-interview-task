module Borrowings
  module Commands
    class SendReturnReminders
      def call(date)
        reminders = Queries::ReturnRemindersDue.new.call(date)
        reminders.each { |reminder| deliver(reminder) }

        Common::SuccessResult.new(reminders.size)
      end

      private

      def deliver(reminder)
        Mailers::ReturnReminderMailer.with(
          email: reminder.reader.email,
          reader_name: reminder.reader.name,
          book_title: reminder.book.title,
          book_author: reminder.book.author,
          due_date: reminder.due_date
        ).public_send(reminder.kind).deliver_later
      end
    end
  end
end
