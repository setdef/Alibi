# frozen_string_literal: true

module Alibi
  class CanonicalForm
    STEP = "    "
    private_constant(:STEP)

    def initialize(blocks)
      @blocks = blocks.map { |items| Block.new(items) }
      freeze
    end

    def to_s
      text = @blocks.map(&:written).join("\n")
      # The reader of alibi files reads the text, so the writer can't write a file that the reader refuses.
      AlibiFile::KdlReader.new(text).nodes
      text
    rescue Error => e
      raise(Error, "the KDL it wrote isn't valid: #{e.message}")
    end

    def sealed
      # The seal is the last block, so a blank line sets it apart, and the digest covers that line.
      Seal.new("#{self}\n").sealed
    end
  end
end
