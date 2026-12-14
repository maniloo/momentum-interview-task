require "rails_helper"

RSpec.describe Books::Models::Book do
  it "is valid with a six-digit serial number, title and author" do
    book = build(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    expect(book).to be_valid
  end

  it "is valid with a serial number starting with zeros (000123)" do
    book = build(:book, serial_number: "000123")

    expect(book).to be_valid
  end

  it "is invalid without a serial number" do
    book = build(:book, serial_number: nil)

    expect(book).not_to be_valid
    expect(book.errors[:serial_number]).to include("can't be blank")
  end

  it "is invalid without a title" do
    book = build(:book, title: nil)

    expect(book).not_to be_valid
    expect(book.errors[:title]).to include("can't be blank")
  end

  it "is invalid without an author" do
    book = build(:book, author: nil)

    expect(book).not_to be_valid
    expect(book.errors[:author]).to include("can't be blank")
  end

  it "is invalid with a serial number shorter than six digits (12345)" do
    book = build(:book, serial_number: "12345")

    expect(book).not_to be_valid
    expect(book.errors[:serial_number]).to include("must be a six-digit number")
  end

  it "is invalid with a serial number longer than six digits (1234567)" do
    book = build(:book, serial_number: "1234567")

    expect(book).not_to be_valid
    expect(book.errors[:serial_number]).to include("must be a six-digit number")
  end

  it "is invalid with a serial number containing non-digits (12a456)" do
    book = build(:book, serial_number: "12a456")

    expect(book).not_to be_valid
    expect(book.errors[:serial_number]).to include("must be a six-digit number")
  end

  it "is invalid with a serial number already used by another book (123456)" do
    create(:book, serial_number: "123456", title: "Dune", author: "Frank Herbert")
    book = build(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

    expect(book).not_to be_valid
    expect(book.errors[:serial_number]).to include("has already been taken")
  end
end
