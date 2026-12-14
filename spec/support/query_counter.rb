module QueryCounter
  IGNORED_QUERY_NAMES = %w[SCHEMA TRANSACTION].freeze

  def count_queries(&block)
    count = 0
    counter = lambda do |*, payload|
      count += 1 unless payload[:cached] || IGNORED_QUERY_NAMES.include?(payload[:name])
    end
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end
end

RSpec.configure do |config|
  config.include QueryCounter
end
