require "rails_helper"

RSpec.describe Readers::Queries::ReadersByIds do
  it "returns the readers with the given ids as domain objects" do
    reader = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
    create(:reader, card_number: "654321", name: "Anna Nowak", email: "anna@example.com")

    result = described_class.new.call([ reader.id ])

    expect(result).to eq([
      Readers::Domain::Reader.new(id: reader.id, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
    ])
  end

  it "skips ids that do not exist" do
    reader = create(:reader)

    result = described_class.new.call([ reader.id, 0 ])

    expect(result.map(&:id)).to eq([ reader.id ])
  end

  it "returns an empty array without querying the database for no ids" do
    queries = count_queries { expect(described_class.new.call([])).to eq([]) }

    expect(queries).to eq(0)
  end
end
