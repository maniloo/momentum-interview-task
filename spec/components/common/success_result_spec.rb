require "rails_helper"

RSpec.describe Common::SuccessResult do
  it "is a success carrying data" do
    result = described_class.new("data")

    expect(result.success?).to be(true)
    expect(result.fail?).to be(false)
    expect(result.data).to eq("data")
  end
end
