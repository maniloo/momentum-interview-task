module Books
  module Controllers
    class BooksController < ApplicationController
      def create
        validation = Schemas::AddBookSchema.call(book_params)
        return render_errors(validation.errors.to_h) if validation.failure?

        result = Public::Api.new.add_book(validation.to_h)

        if result.success?
          render json: result.data.to_h, status: :created
        else
          render_errors(result.error)
        end
      end

      private

      def book_params
        params.require(:book).permit(:serial_number, :title, :author).to_h
      end

      def render_errors(errors)
        render json: { errors: errors }, status: :unprocessable_content
      end
    end
  end
end
