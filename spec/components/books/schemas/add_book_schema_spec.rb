require "rails_helper"

RSpec.describe Books::Schemas::AddBookSchema do
  it "passes with a six-digit serial number, title and author" do
    result = described_class.call(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    expect(result).to be_success
  end

  it "passes with string keys" do
    result = described_class.call("serial_number" => "123456", "title" => "Solaris", "author" => "Stanisław Lem")

    expect(result).to be_success
    expect(result.to_h).to eq(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
  end

  it "fails without a serial number" do
    result = described_class.call(title: "Solaris", author: "Stanisław Lem")

    expect(result.errors.to_h).to eq(serial_number: [ "is missing" ])
  end

  it "fails with a serial number that is not six digits (12a45)" do
    result = described_class.call(serial_number: "12a45", title: "Solaris", author: "Stanisław Lem")

    expect(result.errors.to_h).to eq(serial_number: [ "is in invalid format" ])
  end

  it "fails with an empty title" do
    result = described_class.call(serial_number: "123456", title: "", author: "Stanisław Lem")

    expect(result.errors.to_h).to eq(title: [ "must be filled" ])
  end

  it "fails without an author" do
    result = described_class.call(serial_number: "123456", title: "Solaris")

    expect(result.errors.to_h).to eq(author: [ "is missing" ])
  end
end
