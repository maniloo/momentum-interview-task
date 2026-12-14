require "rails_helper"

RSpec.describe Books::Serializers::BookSerializer do
  it "serializes a book" do
    book = Books::Domain::Book.new(id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    json = described_class.new(book).as_json

    expect(json).to eq(id: 1, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
  end
end
