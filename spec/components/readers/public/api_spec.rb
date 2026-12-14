require "rails_helper"

RSpec.describe Readers::Public::Api do
  subject(:api) { described_class.new }

  describe "#find_reader" do
    it "returns the reader" do
      reader = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

      result = api.find_reader(reader.id)

      expect(result).to be_a(Readers::Domain::Reader)
      expect(result).to have_attributes(id: reader.id, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
    end

    it "returns nil when the reader does not exist" do
      expect(api.find_reader(0)).to be_nil
    end
  end

  describe "#find_readers" do
    it "returns the readers with the given ids" do
      reader = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

      result = api.find_readers([ reader.id ])

      expect(result).to eq([
        Readers::Domain::Reader.new(id: reader.id, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
      ])
    end
  end
end
