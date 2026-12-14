module Common
  class SuccessResult
    attr_reader :data

    def initialize(data = nil)
      @data = data
    end

    def success? = true

    def fail? = false
  end
end
