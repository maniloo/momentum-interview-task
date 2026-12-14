require "rails_helper"
require Rails.root.join("spec/mailers/previews/borrowings/return_reminder_mailer_preview")

RSpec.describe Borrowings::ReturnReminderMailerPreview do
  it "renders the due-soon preview" do
    mail = described_class.new.due_soon

    expect(mail.subject).to eq('Reminder: "Solaris" is due in 3 days')
    expect(mail.body.encoded).to include("Hello Jan Kowalski")
  end

  it "renders the due-today preview" do
    mail = described_class.new.due_today

    expect(mail.subject).to eq('Reminder: "Solaris" is due today')
    expect(mail.body.encoded).to include("Hello Jan Kowalski")
  end
end
