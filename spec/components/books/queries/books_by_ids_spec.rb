require "rails_helper"

RSpec.describe Books::Queries::BooksByIds do
  it "returns the books with the given ids as domain objects" do
    book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    create(:book, serial_number: "654321", title: "Dune", author: "Frank Herbert")

    result = described_class.new.call([ book.id ])

    expect(result).to eq([
      Books::Domain::Book.new(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    ])
  end

  it "skips ids that do not exist" do
    book = create(:book)

    result = described_class.new.call([ book.id, 0 ])

    expect(result.map(&:id)).to eq([ book.id ])
  end

  it "returns an empty array without querying the database for no ids" do
    queries = count_queries { expect(described_class.new.call([])).to eq([]) }

    expect(queries).to eq(0)
  end
end
