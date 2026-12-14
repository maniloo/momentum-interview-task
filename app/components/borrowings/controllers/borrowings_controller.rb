module Borrowings
  module Controllers
    class BorrowingsController < ApplicationController
      include Common::Controllers::ErrorRendering

      def create
        validation = Schemas::BorrowBookSchema.call(borrowing_params)
        return render_validation_errors(validation) if validation.failure?

        result = borrowings_api.borrow_book(validation.to_h)
        return render_error(result.error) if result.fail?

        render json: Serializers::BorrowingSerializer.new(result.data).as_json, status: :created
      end

      private

      def borrowings_api
        @borrowings_api ||= Public::Api.new
      end

      def borrowing_params
        params.require(:borrowing).permit(:book_id, :reader_id).to_h
      end
    end
  end
end
