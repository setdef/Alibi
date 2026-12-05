# frozen_string_literal: true

module Alibi
  class SealedFormat < Format
    HEADER = "Alibi wrote this file. Change it only with alibi init, add, amend, or remove: " \
      "an edit by hand breaks its seal."
    FRAME = %i[format seal].freeze
    private_constant(:HEADER, :FRAME)

    def initialize(version, top, alibi)
      @version = version
      @at_top = top
      @in_alibi = alibi
      super(top, alibi, FRAME)
    end

    def write(alibi_file)
      header = [CanonicalForm::Comment.new(HEADER), CanonicalForm::Node.new("format", [CanonicalForm::Number.new(@version)])]
      CanonicalForm.new([header, *blocks(alibi_file)]).sealed
    end

    private def blocks(alibi_file)
      alibis = alibi_file.alibi_values.map { |path, values| [alibi(path, values)] }
      [@at_top.nodes(alibi_file.values), *alibis]
    end

    private def alibi(path, values)
      CanonicalForm::Node.new("alibi", [CanonicalForm::Quoted.new(path)], @in_alibi.nodes(values))
    end
  end
end
