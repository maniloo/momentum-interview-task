require "rails_helper"

RSpec.describe Common::Error do
  describe ".not_found" do
    it "builds a not found error with the default details" do
      error = described_class.not_found

      expect(error).to have_attributes(code: :not_found, details: { id: [ "not found" ] })
    end

    it "builds a not found error with the given details (book_id)" do
      error = described_class.not_found(book_id: [ "not found" ])

      expect(error).to have_attributes(code: :not_found, details: { book_id: [ "not found" ] })
    end
  end

  describe ".invalid" do
    it "builds an invalid error with the given details" do
      error = described_class.invalid(title: [ "must be filled" ])

      expect(error).to have_attributes(code: :invalid, details: { title: [ "must be filled" ] })
    end
  end
end
