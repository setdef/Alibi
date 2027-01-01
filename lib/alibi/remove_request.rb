# frozen_string_literal: true

# Loaded here because `alibi.rb` loads files in alphabetical order.
require_relative("names_alibi_file")

module Alibi
  class RemoveRequest
    include NamesAlibiFile

    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def asked?
      @parsed.remove?
    end

    def writing(locating, _asking, out)
      Removing.new(self, locating:, out:)
    end

    def refuse_incomplete
      return unless @parsed.remove? && !@parsed.flag?("help")
      raise(BareCommand, "remove") if @parsed.bare?

      fault = unnamed_file || unnamed_alibis || both
      raise(UsageError, fault) if fault
    end

    def ids
      @parsed.values("id")
    end

    def stale?
      @parsed.flag?("stale")
    end

    private def unnamed_file
      return unless @parsed.alibi_files.empty?

      "alibi remove needs the alibi file and the alibis to remove: write alibi remove FILE.kdl ID, " \
        "or alibi remove FILE.kdl --stale"
    end

    private def unnamed_alibis
      return unless ids.empty? && !stale?

      "alibi remove needs the alibis to remove: write alibi remove #{FileWord.new(alibi_file)} ID, with the ID " \
        "that a message about each alibi shows, or alibi remove #{FileWord.new(alibi_file)} --stale"
    end

    private def both
      return unless stale? && !ids.empty?

      "alibi remove takes the IDs of the alibis to remove, or --stale, and this command line has both: write " \
        "alibi remove #{FileWord.new(alibi_file)} ID, or alibi remove #{FileWord.new(alibi_file)} --stale"
    end
  end
end
