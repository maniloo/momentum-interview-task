require "rails_helper"

RSpec.describe HeartbeatJob, type: :job do
  it "is enqueued on the low queue" do
    expect { described_class.perform_later }.to have_enqueued_job(described_class).on_queue("low")
  end

  it "logs a heartbeat" do
    allow(Rails.logger).to receive(:info)
    described_class.perform_now
    expect(Rails.logger).to have_received(:info).with(/\[HeartbeatJob\] alive/)
  end
end
