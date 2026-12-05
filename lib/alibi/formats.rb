# frozen_string_literal: true

module Alibi
  module Formats
    WRITTEN = 1
    public_constant(:WRITTEN)

    def self.by_hand
      Format.new(FormatNodes.new([files, pattern]), FormatNodes.new([snippet, reason, occurrence]))
    end

    def self.one
      SealedFormat.new(WRITTEN, Format.new(FormatNodes.new([about, files, pattern]), FormatNodes.new(answered)))
    end

    def self.about
      FormatNode.new(:about, CanonicalForm::Text, "what the alibi file bans, and why the project bans it")
    end

    def self.answered
      [
        FormatCopy.new(:id, CanonicalForm::Quoted, "the alibi's ID"),
        snippet,
        occurrence,
        FormatNode.new(:tried, CanonicalForm::Text, "what was tried, to fix the code instead"),
        FormatNode.new(:evidence, CanonicalForm::Text, "what shows that the match is necessary there"),
        FormatNode.new(:unfixable, CanonicalForm::Text, "why a fix is impossible"),
        reason,
      ]
    end

    def self.files
      FormatNode.new(:files, CanonicalForm::Quoted, "the glob of the files to check")
    end

    def self.pattern
      FormatNode.new(:pattern, CanonicalForm::Raw, "a regexp")
    end

    def self.snippet
      FormatNode.new(:snippet, CanonicalForm::Text, "lines copied from the file that hold the match")
    end

    def self.reason
      FormatNode.new(:reason, CanonicalForm::Text, "why the match is necessary there")
    end

    def self.occurrence
      FormatNumber.new(:occurrence, "which of the matches in the snippet, counting from 1")
    end
    private_class_method(:about, :answered, :files, :pattern, :snippet, :reason, :occurrence)
  end
end
