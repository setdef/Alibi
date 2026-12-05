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
      raise(Error, hand_written) if @nodes.named(:format).empty?

      vet_version
      vet_seal
      Formats.one
    end

    private def hand_written
      HandWritten.new(@name, copied).to_s
    end

    private def copied
      # A copy of an example has the example's glob and pattern, whatever its file is called.
      Examples.new.matching(@nodes.string(:files), @nodes.string(:pattern))
    rescue Error
      # A file that is no copy may hold anything in these nodes, and the refusal of it judges none.
      []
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
