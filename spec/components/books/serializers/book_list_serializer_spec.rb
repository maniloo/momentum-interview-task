require "rails_helper"

RSpec.describe Books::Serializers::BookListSerializer do
  it "serializes a book that is not borrowed as available" do
    book = Books::Domain::BookWithBorrowingStatus.new(id: 1, serial_number: "123456", title: "Solaris",
                                                      author: "Stanisław Lem", borrowed: false)

    json = described_class.new([ book ]).as_json

    expect(json).to eq([
      { id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem", status: "available" }
    ])
  end

  it "serializes a borrowed book as borrowed" do
    book = Books::Domain::BookWithBorrowingStatus.new(id: 1, serial_number: "123456", title: "Solaris",
                                                      author: "Stanisław Lem", borrowed: true)

    json = described_class.new([ book ]).as_json

    expect(json).to eq([
      { id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem", status: "borrowed" }
    ])
  end

  it "serializes an empty list" do
    expect(described_class.new([]).as_json).to eq([])
  end
end
