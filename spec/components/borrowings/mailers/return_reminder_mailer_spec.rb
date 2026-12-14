require "rails_helper"

RSpec.describe Borrowings::Mailers::ReturnReminderMailer do
  describe "#due_soon" do
    it "reminds the reader that the book is due in 3 days" do
      mail = described_class.with(email: "jan@example.com", reader_name: "Jan Kowalski", book_title: "Solaris",
                                  book_author: "Stanisław Lem", due_date: Date.new(2026, 12, 17)).due_soon

      expect(mail.to).to eq([ "jan@example.com" ])
      expect(mail.subject).to eq('Reminder: "Solaris" is due in 3 days')
      expect(mail.body.encoded).to include("Hello Jan Kowalski")
      expect(mail.body.encoded).to include('"Solaris" by Stanisław Lem is due in 3 days, on 2026-12-17')
    end
  end

  describe "#due_today" do
    it "reminds the reader that the book is due today" do
      mail = described_class.with(email: "jan@example.com", reader_name: "Jan Kowalski", book_title: "Solaris",
                                  book_author: "Stanisław Lem", due_date: Date.new(2026, 12, 14)).due_today

      expect(mail.to).to eq([ "jan@example.com" ])
      expect(mail.subject).to eq('Reminder: "Solaris" is due today')
      expect(mail.body.encoded).to include("Hello Jan Kowalski")
      expect(mail.body.encoded).to include('"Solaris" by Stanisław Lem is due today, 2026-12-14')
    end
  end
end
