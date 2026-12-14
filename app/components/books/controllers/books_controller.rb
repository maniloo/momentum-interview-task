module Books
  module Controllers
    class BooksController < ApplicationController
      def index
        books = books_api.list_books_with_borrowing_status

        render json: Serializers::BookListSerializer.new(books).as_json
      end

      def create
        validation = Schemas::AddBookSchema.call(book_params)
        return render_errors(validation.errors.to_h) if validation.failure?

        result = books_api.add_book(validation.to_h)

        if result.success?
          render json: result.data.to_h, status: :created
        else
          render_errors(result.error)
        end
      end

      def destroy
        validation = Schemas::DeleteBookSchema.call(id: params[:id])
        return render_errors(validation.errors.to_h) if validation.failure?

        result = books_api.delete_book(validation.to_h[:id])

        if result.success?
          head :no_content
        elsif result.error == :not_found
          render json: { errors: { id: [ "not found" ] } }, status: :not_found
        else
          render_errors(result.error)
        end
      end

      private

      def books_api
        @books_api ||= Public::Api.new
      end

      def book_params
        params.require(:book).permit(:serial_number, :title, :author).to_h
      end

      def render_errors(errors)
        render json: { errors: errors }, status: :unprocessable_content
      end
    end
  end
end
