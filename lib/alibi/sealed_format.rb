# frozen_string_literal: true

module Alibi
  class SealedFormat
    HEADER = "Alibi wrote this file. Change it only with alibi init, add, amend, or remove: " \
      "an edit by hand breaks its seal."
    private_constant(:HEADER)

    def initialize(version, format)
      @version = version
      @format = format
      freeze
    end

    def write(alibi_file)
      header = [CanonicalForm::Comment.new(HEADER), CanonicalForm::Node.new("format", [CanonicalForm::Number.new(@version)])]
      CanonicalForm.new([header, *@format.blocks(alibi_file)]).sealed
    end
  end
end
