require "rails_helper"

RSpec.describe Readers::Repositories::ReaderMapper do
  subject(:mapper) { described_class.new }

  describe "#to_domain" do
    it "maps a reader record to a domain reader" do
      record = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

      reader = mapper.to_domain(record)

      expect(reader).to eq(
        Readers::Domain::Reader.new(id: record.id, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
      )
    end
  end

  describe "#to_db" do
    it "maps a domain reader to record attributes without the id" do
      reader = Readers::Domain::Reader.new(id: nil, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

      attributes = mapper.to_db(reader)

      expect(attributes).to eq(card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
    end
  end
end
