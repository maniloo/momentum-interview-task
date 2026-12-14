module Common
  module Controllers
    module ErrorRendering
      STATUSES = {
        not_found: :not_found,
        invalid: :unprocessable_content
      }.freeze

      private

      def render_error(error)
        render json: { errors: error.details }, status: STATUSES.fetch(error.code)
      end

      def render_validation_errors(validation)
        render_error(Error.invalid(validation.errors.to_h))
      end
    end
  end
end
