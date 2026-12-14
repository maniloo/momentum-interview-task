module Common
  Error = Data.define(:code, :details) do
    def self.not_found(details = { id: [ "not found" ] })
      new(code: :not_found, details: details)
    end

    def self.invalid(details)
      new(code: :invalid, details: details)
    end
  end
end
