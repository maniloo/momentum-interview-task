require "rails_helper"

RSpec.describe Books::Public::Api do
  subject(:api) { described_class.new }

  describe "#add_book" do
    it "adds the book and returns it" do
      result = api.add_book(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Books::Domain::Book)
      expect(result.data).to have_attributes(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end

    it "returns errors when the book cannot be added (serial number 123456 taken)" do
      create(:book, serial_number: "123456", title: "Dune", author: "Frank Herbert")

      result = api.add_book(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(serial_number: [ "is already taken" ])
    end
  end
end
