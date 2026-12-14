require "rails_helper"

RSpec.describe "Borrowings", type: :request do
  describe "POST /borrowings" do
    it "borrows the book and returns the borrowing" do
      book = create(:book)
      reader = create(:reader)

      travel_to(Date.new(2026, 12, 14)) do
        post "/borrowings", params: { borrowing: { book_id: book.id, reader_id: reader.id } }, as: :json
      end

      expect(response).to have_http_status(:created)
      expect(response.parsed_body).to include("book_id" => book.id, "reader_id" => reader.id, "borrow_date" => "2026-12-14",
                                              "due_date" => "2027-01-13", "return_date" => nil)
      expect(response.parsed_body["id"]).to be_present
    end

    it "returns validation errors when params are invalid" do
      post "/borrowings", params: { borrowing: { book_id: "abc" } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "book_id" => [ "must be an integer" ], "reader_id" => [ "is missing" ] })
      expect(Borrowings::Models::Borrowing.count).to eq(0)
    end

    it "returns an error when the book does not exist" do
      reader = create(:reader)

      post "/borrowings", params: { borrowing: { book_id: 999999, reader_id: reader.id } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "book_id" => [ "does not exist" ] })
    end

    it "returns an error when the reader does not exist" do
      book = create(:book)

      post "/borrowings", params: { borrowing: { book_id: book.id, reader_id: 999999 } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "reader_id" => [ "does not exist" ] })
    end

    it "returns an error when the book is already borrowed" do
      book = create(:book)
      create(:borrowing, book_id: book.id, return_date: nil)
      reader = create(:reader)

      post "/borrowings", params: { borrowing: { book_id: book.id, reader_id: reader.id } }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "book_id" => [ "is already borrowed" ] })
      expect(Borrowings::Models::Borrowing.count).to eq(1)
    end
  end

  describe "POST /borrowings/:borrowing_id/return" do
    it "returns the book and responds with the borrowing" do
      borrowing = create(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: nil)

      travel_to(Date.new(2026, 12, 14)) do
        post "/borrowings/#{borrowing.id}/return", as: :json
      end

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to include("id" => borrowing.id, "return_date" => "2026-12-14")
      expect(borrowing.reload.return_date).to eq(Date.new(2026, 12, 14))
    end

    it "returns not found when the borrowing does not exist" do
      post "/borrowings/999999/return", as: :json

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "not found" ] })
    end

    it "returns an error when the book is already returned" do
      borrowing = create(:borrowing, borrow_date: Date.new(2026, 12, 1), return_date: Date.new(2026, 12, 10))

      post "/borrowings/#{borrowing.id}/return", as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "is already returned" ] })
    end

    it "returns validation errors when the id is not an integer (abc)" do
      post "/borrowings/abc/return", as: :json

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body).to eq("errors" => { "id" => [ "must be an integer" ] })
    end
  end
end
