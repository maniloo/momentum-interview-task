require "rails_helper"

RSpec.describe Readers::Models::Reader do
  it "is valid with a six-digit card number, name and email" do
    reader = build(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

    expect(reader).to be_valid
  end

  it "is valid with a card number starting with zeros (000123)" do
    reader = build(:reader, card_number: "000123")

    expect(reader).to be_valid
  end

  it "is invalid without a card number" do
    reader = build(:reader, card_number: nil)

    expect(reader).not_to be_valid
    expect(reader.errors[:card_number]).to include("can't be blank")
  end

  it "is invalid with a card number shorter than six digits (12345)" do
    reader = build(:reader, card_number: "12345")

    expect(reader).not_to be_valid
    expect(reader.errors[:card_number]).to include("must be a six-digit number")
  end

  it "is invalid with a card number longer than six digits (1234567)" do
    reader = build(:reader, card_number: "1234567")

    expect(reader).not_to be_valid
    expect(reader.errors[:card_number]).to include("must be a six-digit number")
  end

  it "is invalid with a card number containing non-digits (12a456)" do
    reader = build(:reader, card_number: "12a456")

    expect(reader).not_to be_valid
    expect(reader.errors[:card_number]).to include("must be a six-digit number")
  end

  it "is invalid with a card number already used by another reader (123456)" do
    create(:reader, card_number: "123456", name: "Anna Nowak", email: "anna@example.com")
    reader = build(:reader, card_number: "123456", name: "Jan Kowalski", email: "jan@example.com")

    expect(reader).not_to be_valid
    expect(reader.errors[:card_number]).to include("has already been taken")
  end

  it "is invalid without a name" do
    reader = build(:reader, name: nil)

    expect(reader).not_to be_valid
    expect(reader.errors[:name]).to include("can't be blank")
  end

  it "is invalid without an email" do
    reader = build(:reader, email: nil)

    expect(reader).not_to be_valid
    expect(reader.errors[:email]).to include("can't be blank")
  end

  it "is invalid with a malformed email (jan.example.com)" do
    reader = build(:reader, email: "jan.example.com")

    expect(reader).not_to be_valid
    expect(reader.errors[:email]).to include("is invalid")
  end

  it "is invalid with an email already used by another reader (jan@example.com)" do
    create(:reader, card_number: "111111", name: "Anna Nowak", email: "jan@example.com")
    reader = build(:reader, card_number: "222222", name: "Jan Kowalski", email: "jan@example.com")

    expect(reader).not_to be_valid
    expect(reader.errors[:email]).to include("has already been taken")
  end

  it "normalizes the email by stripping whitespace and downcasing (' Jan@Example.COM ')" do
    reader = build(:reader, email: " Jan@Example.COM ")

    expect(reader.email).to eq("jan@example.com")
  end

  it "is invalid with an email differing only in case from another reader's (JAN@example.com)" do
    create(:reader, card_number: "111111", name: "Anna Nowak", email: "jan@example.com")
    reader = build(:reader, card_number: "222222", name: "Jan Kowalski", email: "JAN@example.com")

    expect(reader).not_to be_valid
    expect(reader.errors[:email]).to include("has already been taken")
  end
end
