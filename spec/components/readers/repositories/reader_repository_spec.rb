require "rails_helper"

RSpec.describe Readers::Repositories::ReaderRepository do
  describe "#find" do
    it "returns the reader" do
      record = create(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

      reader = described_class.new.find(record.id)

      expect(reader).to eq(
        Readers::Domain::Reader.new(id: record.id, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")
      )
    end

    it "returns nil when the reader does not exist" do
      expect(described_class.new.find(0)).to be_nil
    end
  end
end
