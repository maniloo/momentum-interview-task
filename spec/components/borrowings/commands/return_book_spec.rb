require "rails_helper"

RSpec.describe Borrowings::Commands::ReturnBook do
  it "sets today's date as the return date (2026-12-14)" do
    record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: nil)

    result = travel_to(Date.new(2026, 12, 14)) { described_class.new.call(record.id) }

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to have_attributes(id: record.id, return_date: Date.new(2026, 12, 14))
    expect(record.reload.return_date).to eq(Date.new(2026, 12, 14))
  end

  it "returns a not found error when the borrowing does not exist" do
    result = described_class.new.call(0)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.not_found)
  end

  it "returns an error and keeps the return date when the book is already returned (2026-12-10)" do
    record = create(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

    result = travel_to(Date.new(2026, 12, 14)) { described_class.new.call(record.id) }

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(Common::Error.invalid(id: [ "is already returned" ]))
    expect(record.reload.return_date).to eq(Date.new(2026, 12, 10))
  end
end
