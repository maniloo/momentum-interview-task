require "rails_helper"

RSpec.describe Borrowings::Commands::SendReturnReminders do
  it "enqueues a due-soon email for a borrowing due in 3 days" do
    book = create(:book, title: "Solaris", author: "Stanisław Lem")
    reader = create(:reader, name: "Jan Kowalski", email: "jan@example.com")
    create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 11, 17),
                       due_date: Date.new(2026, 12, 17), return_date: nil)

    expect { described_class.new.call(Date.new(2026, 12, 14)) }
      .to have_enqueued_mail(Borrowings::Mailers::ReturnReminderMailer, :due_soon)
      .with(params: { email: "jan@example.com", reader_name: "Jan Kowalski", book_title: "Solaris",
                      book_author: "Stanisław Lem", due_date: Date.new(2026, 12, 17) }, args: [])
  end

  it "enqueues a due-today email for a borrowing due today" do
    book = create(:book, title: "Solaris", author: "Stanisław Lem")
    reader = create(:reader, name: "Jan Kowalski", email: "jan@example.com")
    create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 11, 14),
                       due_date: Date.new(2026, 12, 14), return_date: nil)

    expect { described_class.new.call(Date.new(2026, 12, 14)) }
      .to have_enqueued_mail(Borrowings::Mailers::ReturnReminderMailer, :due_today)
      .with(params: { email: "jan@example.com", reader_name: "Jan Kowalski", book_title: "Solaris",
                      book_author: "Stanisław Lem", due_date: Date.new(2026, 12, 14) }, args: [])
  end

  it "returns the number of reminders sent" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)
    create(:borrowing, borrow_date: Date.new(2026, 11, 17), due_date: Date.new(2026, 12, 17), return_date: nil)

    result = described_class.new.call(Date.new(2026, 12, 14))

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to eq(2)
  end

  it "enqueues nothing when there is nothing to remind about" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 20), due_date: Date.new(2026, 12, 20), return_date: nil)

    expect { described_class.new.call(Date.new(2026, 12, 14)) }.not_to have_enqueued_mail
  end
end
