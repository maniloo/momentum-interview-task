module Borrowings
  class ReturnReminderMailerPreview < ActionMailer::Preview
    def due_soon
      Borrowings::Mailers::ReturnReminderMailer.with(sample_params).due_soon
    end

    def due_today
      Borrowings::Mailers::ReturnReminderMailer.with(sample_params).due_today
    end

    private

    def sample_params
      {
        email: "jan@example.com",
        reader_name: "Jan Kowalski",
        book_title: "Solaris",
        book_author: "Stanisław Lem",
        due_date: Date.current
      }
    end
  end
end
