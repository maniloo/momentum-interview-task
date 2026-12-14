require "rails_helper"

RSpec.describe Borrowings::Schemas::ReturnBookSchema do
  it "passes with a positive integer id and coerces a string (\"42\")" do
    result = described_class.call(id: "42")

    expect(result).to be_success
    expect(result.to_h).to eq(id: 42)
  end

  it "fails without an id" do
    result = described_class.call({})

    expect(result.errors.to_h).to eq(id: [ "is missing" ])
  end

  it "fails with an id that is not an integer (abc)" do
    result = described_class.call(id: "abc")

    expect(result.errors.to_h).to eq(id: [ "must be an integer" ])
  end

  it "fails with an id that is not positive (0)" do
    result = described_class.call(id: "0")

    expect(result.errors.to_h).to eq(id: [ "must be greater than 0" ])
  end
end
