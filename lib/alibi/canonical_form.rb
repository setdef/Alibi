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
      # Not with ferro-kdl, which writes the strings of a new node on one line, with escapes that a reviewer can't
      # read.
      text = @blocks.map(&:written).join("\n")
      AlibiFile::KdlReader.new(text).nodes
      text
    rescue Error => e
      raise(Error, "the KDL it wrote isn't valid: #{e.message}")
    end

    def sealed
      # The seal covers the blank line above it too.
      Seal.new("#{self}\n").sealed
    end
  end
end
