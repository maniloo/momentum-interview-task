require "rails_helper"

RSpec.describe "Books", type: :request do
  describe "POST /books" do
    it "creates the book and returns it" do
      post "/books", params: { book: { serial_number: "123456", title: "Solaris", author: "Stanisław Lem" } }, as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("serial_number" => "123456", "title" => "Solaris", "author" => "Stanisław Lem")
      expect(response.parsed_body["id"]).to be_present
      expect(Books::Models::Book.exists?(serial_number: "123456")).to be(true)
    end

    it "returns validation errors and creates nothing when params are invalid" do
      post "/books", params: { book: { serial_number: "12345", title: "", author: "Stanisław Lem" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "serial_number" => [ "is in invalid format" ], "title" => [ "must be filled" ] })
      expect(Books::Models::Book.count).to eq(0)
    end

    it "returns an error when the serial number is taken (123456)" do
      create(:book, serial_number: "123456", title: "Dune", author: "Frank Herbert")

      post "/books", params: { book: { serial_number: "123456", title: "Solaris", author: "Stanisław Lem" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "serial_number" => [ "is already taken" ] })
      expect(Books::Models::Book.count).to eq(1)
    end

    it "accepts book attributes at the top level of the JSON body" do
      post "/books", params: { serial_number: "123456", title: "Solaris", author: "Stanisław Lem" }, as: :json

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("serial_number" => "123456", "title" => "Solaris", "author" => "Stanisław Lem")
    end
  end
end
