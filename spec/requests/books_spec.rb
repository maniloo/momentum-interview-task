require "rails_helper"

RSpec.describe "Books", type: :request do
  describe "GET /books" do
    it "returns all books with their status" do
      available_book = create(:book, serial_number: "111111", title: "Solaris", author: "Stanisław Lem",
                                     created_at: Time.zone.local(2026, 12, 1))
      borrowed_book = create(:book, serial_number: "222222", title: "Dune", author: "Frank Herbert",
                                    created_at: Time.zone.local(2026, 12, 2))
      create(:borrowing, book_id: borrowed_book.id, return_date: nil)

      get "/books", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq([
        { "id" => available_book.id, "serial_number" => "111111", "title" => "Solaris",
          "author" => "Stanisław Lem", "status" => "available" },
        { "id" => borrowed_book.id, "serial_number" => "222222", "title" => "Dune",
          "author" => "Frank Herbert", "status" => "borrowed" }
      ])
    end
  end

  describe "GET /books/:id" do
    it "returns the book with its borrowing history" do
      book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")
      reader = create(:reader, card_number: "000123", name: "Jan Kowalski", email: "jan@example.com")
      borrowing = create(:borrowing, book_id: book.id, reader_id: reader.id, borrow_date: Date.new(2026, 12, 1),
                                     due_date: Date.new(2026, 12, 31), return_date: nil)

      get "/books/#{book.id}", as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq(
        "id" => book.id, "serial_number" => "123456", "title" => "Solaris", "author" => "Stanisław Lem",
        "status" => "borrowed",
        "borrowings" => [
          { "id" => borrowing.id, "borrow_date" => "2026-12-01", "due_date" => "2026-12-31", "return_date" => nil,
            "reader" => { "id" => reader.id, "card_number" => "000123", "name" => "Jan Kowalski",
                          "email" => "jan@example.com" } }
        ]
      )
    end

    it "returns not found when the book does not exist" do
      get "/books/999999", as: :json

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "not found" ] })
    end

    it "returns validation errors when the id is not an integer (abc)" do
      get "/books/abc", as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "must be an integer" ] })
    end
  end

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
  end

  describe "DELETE /books/:id" do
    it "deletes the book" do
      book = create(:book, serial_number: "123456", title: "Solaris", author: "Stanisław Lem")

      delete "/books/#{book.id}", as: :json

      expect(response).to have_http_status(:no_content)
      expect(Books::Models::Book.exists?(book.id)).to be(false)
    end

    it "returns not found when the book does not exist" do
      delete "/books/999999", as: :json

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "not found" ] })
    end

    it "returns an error and keeps the book when it is currently borrowed" do
      book = create(:book)
      create(:borrowing, book_id: book.id, return_date: nil)

      delete "/books/#{book.id}", as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "is currently borrowed" ] })
      expect(Books::Models::Book.exists?(book.id)).to be(true)
    end

    it "returns validation errors when the id is not an integer (abc)" do
      delete "/books/abc", as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "must be an integer" ] })
    end
  end
end
