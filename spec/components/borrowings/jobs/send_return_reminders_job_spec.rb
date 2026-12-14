require "rails_helper"

RSpec.describe Borrowings::Jobs::SendReturnRemindersJob, type: :job do
  it "is enqueued on the default queue" do
    expect { described_class.perform_later }.to have_enqueued_job(described_class).on_queue("default")
  end

  it "sends the reminders for today (2026-12-14)" do
    create(:borrowing, borrow_date: Date.new(2026, 11, 14), due_date: Date.new(2026, 12, 14), return_date: nil)

    travel_to(Time.zone.local(2026, 12, 14, 8)) do
      expect { described_class.perform_now }
        .to have_enqueued_mail(Borrowings::Mailers::ReturnReminderMailer, :due_today)
    end
  end
end
