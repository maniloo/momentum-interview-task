module Borrowings
  module Jobs
    class SendReturnRemindersJob < ApplicationJob
      queue_as :default

      def perform
        borrowings_api.send_return_reminders(Date.current)
      end

      private

      def borrowings_api
        @borrowings_api ||= Public::Api.new
      end
    end
  end
end
