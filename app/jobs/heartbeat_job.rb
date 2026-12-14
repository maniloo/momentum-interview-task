class HeartbeatJob < ApplicationJob
  queue_as :low

  def perform
    Rails.logger.info("[HeartbeatJob] alive at #{Time.current.iso8601}")
  end
end
