require "rails_helper"

RSpec.describe Borrowings::Schemas::BorrowBookSchema do
  it "passes with positive integer ids and coerces strings (\"1\", \"2\")" do
    result = described_class.call(book_id: "1", reader_id: "2")

    expect(result).to be_success
    expect(result.to_h).to eq(book_id: 1, reader_id: 2)
  end

  it "fails without a book id" do
    result = described_class.call(reader_id: 2)

    expect(result.errors.to_h).to eq(book_id: [ "is missing" ])
  end

  it "fails without a reader id" do
    result = described_class.call(book_id: 1)

    expect(result.errors.to_h).to eq(reader_id: [ "is missing" ])
  end

  it "fails with a book id that is not an integer (abc)" do
    result = described_class.call(book_id: "abc", reader_id: 2)

    expect(result.errors.to_h).to eq(book_id: [ "must be an integer" ])
  end

  it "fails with a reader id that is not positive (0)" do
    result = described_class.call(book_id: 1, reader_id: 0)

    expect(result.errors.to_h).to eq(reader_id: [ "must be greater than 0" ])
  end
end
