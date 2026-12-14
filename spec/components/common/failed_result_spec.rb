require "rails_helper"

RSpec.describe Common::FailedResult do
  it "is a failure carrying an error" do
    result = described_class.new(Common::Error.invalid(title: [ "must be filled" ]))

    expect(result.success?).to be(false)
    expect(result.fail?).to be(true)
    expect(result.error).to eq(Common::Error.invalid(title: [ "must be filled" ]))
  end
end
