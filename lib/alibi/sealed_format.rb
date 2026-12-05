# frozen_string_literal: true

module Alibi
  class SealedFormat
    HEADER = "Alibi wrote this file. Change it only with alibi init, add, amend, or remove: " \
      "an edit by hand breaks its seal."
    FRAME = { format: "the format version", seal: "the seal" }.freeze
    private_constant(:HEADER, :FRAME)
    CHANGED = "something other than Alibi changed the alibi file; undo that change"
    public_constant(:CHANGED)

    def initialize(version, format)
      @version = version
      @format = format
      freeze
    end

    def vet(nodes)
      @format.vet(nodes, FRAME)
    end

    def alibis(nodes)
      @format.alibis(nodes)
    end

    def check(nodes, alibi_file)
      @format.check(nodes, alibi_file)
    end

    def write(alibi_file)
      header = [CanonicalForm::Comment.new(HEADER), CanonicalForm::Node.new("format", [CanonicalForm::Number.new(@version)])]
      CanonicalForm.new([header, *@format.blocks(alibi_file)]).sealed
    end
  end
end
