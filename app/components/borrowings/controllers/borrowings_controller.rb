module Borrowings
  module Controllers
    class BorrowingsController < ApplicationController
      def create
        validation = Schemas::BorrowBookSchema.call(borrowing_params)
        return render_errors(validation.errors.to_h) if validation.failure?

        result = borrowings_api.borrow_book(validation.to_h)

        if result.success?
          render json: result.data.to_h, status: :created
        else
          render_errors(result.error)
        end
      end

      private

      def borrowings_api
        @borrowings_api ||= Public::Api.new
      end

      def borrowing_params
        params.require(:borrowing).permit(:book_id, :reader_id).to_h
      end

      def render_errors(errors)
        render json: { errors: errors }, status: :unprocessable_content
      end
    end
  end
end
