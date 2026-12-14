require "rails_helper"

RSpec.describe Books::Repositories::BookRepository do
  describe "#create" do
    it "persists the book and returns it with an id" do
      book = Books::Domain::Book.new(id: nil, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = described_class.new.create(book)

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Books::Domain::Book)
      expect(result.data.id).to be_present
      expect(result.data).to have_attributes(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      expect(Books::Models::Book.find(result.data.id))
        .to have_attributes(serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    end

    it "returns a failed result when the record is invalid" do
      book = Books::Domain::Book.new(id: nil, serial_number: "123456", title: "Solaris", author: nil)

      result = described_class.new.create(book)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.invalid(author: [ "can't be blank" ]))
      expect(Books::Models::Book.count).to eq(0)
    end
  end

  describe "#find" do
    it "returns the book" do
      record = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      book = described_class.new.find(record.id)

      expect(book).to eq(
        Books::Domain::Book.new(id: record.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      )
    end

    it "returns nil when the book does not exist" do
      expect(described_class.new.find(0)).to be_nil
    end
  end

  describe "#delete" do
    it "removes the book and returns it" do
      record = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = described_class.new.delete(record.id)

      expect(result).to be_a(Common::SuccessResult)
      expect(result.data).to be_a(Books::Domain::Book)
      expect(result.data).to have_attributes(id: record.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      expect(Books::Models::Book.exists?(record.id)).to be(false)
    end

    it "returns a not found error when the book does not exist" do
      create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      result = described_class.new.delete(0)

      expect(result).to be_a(Common::FailedResult)
      expect(result.error).to eq(Common::Error.not_found)
      expect(Books::Models::Book.count).to eq(1)
    end
  end
end
