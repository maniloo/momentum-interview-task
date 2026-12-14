module Common
  class FailedResult
    attr_reader :error

    def initialize(error)
      @error = error
    end

    def success? = false

    def fail? = true
  end
end
