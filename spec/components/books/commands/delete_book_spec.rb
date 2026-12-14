require "rails_helper"

RSpec.describe Books::Commands::DeleteBook do
  it "deletes the book and returns it" do
    book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    result = described_class.new.call(book.id)

    expect(result).to be_a(Common::SuccessResult)
    expect(result.data).to have_attributes(id: book.id, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
    expect(Books::Models::Book.exists?(book.id)).to be(false)
  end

  it "returns a not found error and deletes nothing when the book does not exist" do
    create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    result = described_class.new.call(0)

    expect(result).to be_a(Common::FailedResult)
    expect(result.error).to eq(:not_found)
    expect(Books::Models::Book.count).to eq(1)
  end
end
