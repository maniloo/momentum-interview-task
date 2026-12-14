require "rails_helper"

RSpec.describe Books::Queries::SerialNumberTaken do
  it "returns true when a book with the serial number exists (123456)" do
    create(:book, serial_number: "123456")

    expect(described_class.new.call("123456")).to be(true)
  end

  it "returns false when no book has the serial number (654321)" do
    create(:book, serial_number: "123456")

    expect(described_class.new.call("654321")).to be(false)
  end
end
