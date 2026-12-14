module Borrowings
  module Controllers
    class ReturnsController < ApplicationController
      def create
        validation = Schemas::ReturnBookSchema.call(id: params[:borrowing_id])
        return render_errors(validation.errors.to_h) if validation.failure?

        result = borrowings_api.return_book(validation.to_h[:id])

        if result.success?
          render json: result.data.to_h, status: :ok
        elsif result.error == :not_found
          render json: { errors: { id: [ "not found" ] } }, status: :not_found
        else
          render_errors(result.error)
        end
      end

      private

      def borrowings_api
        @borrowings_api ||= Public::Api.new
      end

      def render_errors(errors)
        render json: { errors: errors }, status: :unprocessable_content
      end
    end
  end
end
