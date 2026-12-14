module Borrowings
  module Controllers
    class ReturnsController < ApplicationController
      include Common::Controllers::ErrorRendering

      def create
        validation = Schemas::ReturnBookSchema.call(id: params[:borrowing_id])
        return render_validation_errors(validation) if validation.failure?

        result = borrowings_api.return_book(validation.to_h[:id])
        return render_error(result.error) if result.fail?

        render json: Serializers::BorrowingSerializer.new(result.data).as_json
      end

      private

      def borrowings_api
        @borrowings_api ||= Public::Api.new
      end
    end
  end
end
