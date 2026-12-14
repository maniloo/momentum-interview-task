require "rails_helper"

RSpec.describe Books::Commands::AddBook do
  it "adds the book and returns it" do
    result = described_class.new.call(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to have_attributes(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    expect(Books::Models::Book.exists?(serial_number: "123456")).to be(true)
  end

  it "returns validation errors and adds nothing when params are invalid" do
    result = described_class.new.call(serial_number: "12345", title: "", author: "Stanisław Lem")

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(serial_number: [ "is in invalid format" ], title: [ "must be filled" ])
    expect(Books::Models::Book.count).to eq(0)
  end

  it "returns an error and adds nothing when the serial number is taken (123456)" do
    create(:book, serial_number: "123456", title: "Dune", author: "Frank Herbert")

    result = described_class.new.call(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(serial_number: [ "is already taken" ])
    expect(Books::Models::Book.count).to eq(1)
  end
end
