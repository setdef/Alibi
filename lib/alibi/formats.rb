# frozen_string_literal: true

module Alibi
  module Formats
    def self.by_hand
      top = [FormatNode.new(:files, "the glob of the files to check"), FormatNode.new(:pattern, "a regexp")]
      alibi = [
        FormatNode.new(:snippet, "lines copied from the file that hold the match"),
        FormatNode.new(:reason, "why the match is necessary there"),
        FormatNumber.new(:occurrence, "which of the matches in the snippet, counting from 1"),
      ]
      Format.new(FormatNodes.new(top), FormatNodes.new(alibi))
    end
  end
end
