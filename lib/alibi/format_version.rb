# frozen_string_literal: true

module Alibi
  class FormatVersion
    SEALS = {
      mismatched: "the seal doesn't match the text above it",
      misplaced: "the seal isn't the last line",
      missing: "the alibi file has `format 1` and no seal",
    }.freeze
    private_constant(:SEALS)

    def initialize(nodes, source, name)
      @nodes = nodes
      @source = source
      @name = name
      freeze
    end

    def format
      raise(Error, HandWritten.new(@name).to_s) if @nodes.named(:format).empty?

      vet_version
      vet_seal
      Formats.one
    end

    private def vet_version
      @nodes.at_most_once(:format)
      version = @nodes.named(:format).first.integer
      return if version == Formats::WRITTEN

      raise(Error, "the alibi file is in format #{version}, #{(version > Formats::WRITTEN) ? newer : none}")
    end

    private def newer
      "newer than Alibi #{VERSION} reads, which is format #{Formats::WRITTEN}: read it with the Alibi that wrote it, " \
        "or a newer one"
    end

    private def none
      "and there is none: Alibi writes format #{Formats::WRITTEN}"
    end

    private def vet_seal
      seal = SEALS[SealedFile.new(@source).state]
      raise(Error, "#{seal}: #{Format::CHANGED}") if seal

      # A second seal sits in the text above the last one, so the digest says nothing about it.
      @nodes.once(:seal, "the seal")
    end
  end
end
