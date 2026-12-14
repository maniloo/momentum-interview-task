require "rails_helper"

RSpec.describe Books::Repositories::BookMapper do
  subject(:mapper) { described_class.new }

  describe "#to_domain" do
    it "maps a book record to a domain book" do
      record = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      book = mapper.to_domain(record)

      expect(book).to eq(
        Books::Domain::Book.new(id: record.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      )
    end
  end

  describe "#to_db" do
    it "maps a domain book to record attributes without the id" do
      book = Books::Domain::Book.new(id: nil, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      attributes = mapper.to_db(book)

      expect(attributes).to eq(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end
  end
end
