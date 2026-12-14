module Books
  module Controllers
    class BooksController < ApplicationController
      include Common::Controllers::ErrorRendering

      def index
        books = books_api.list_books_with_borrowing_status

        render json: Serializers::BookListSerializer.new(books).as_json
      end

      def show
        validation = Schemas::ShowBookSchema.call(id: params[:id])
        return render_validation_errors(validation) if validation.failure?

        book = books_api.find_book_with_borrowing_history(validation.to_h[:id])
        return render_error(Common::Error.not_found) unless book

        render json: Serializers::BookDetailsSerializer.new(book).as_json
      end

      def create
        validation = Schemas::AddBookSchema.call(book_params)
        return render_validation_errors(validation) if validation.failure?

        result = books_api.add_book(validation.to_h)
        return render_error(result.error) if result.fail?

        render json: Serializers::BookSerializer.new(result.data).as_json, status: :created
      end

      def destroy
        validation = Schemas::DeleteBookSchema.call(id: params[:id])
        return render_validation_errors(validation) if validation.failure?

        result = books_api.delete_book(validation.to_h[:id])
        return render_error(result.error) if result.fail?

        head :no_content
      end

      private

      def books_api
        @books_api ||= Public::Api.new
      end

      def book_params
        params.require(:book).permit(:serial_number, :title, :author).to_h
      end
    end
  end
end
