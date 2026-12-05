# frozen_string_literal: true

module Alibi
  class AddRequest
    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def asked?
      @parsed.add?
    end

    def writing(locating:, asking:, out:)
      Adding.new(self, locating:, asking:, out:)
    end

    def refuse_incomplete
      # `alibi add --help` asks for the help, which needs no alibi file.
      return unless @parsed.add? && !@parsed.flag?("help")
      # clig.dev asks for concise help when a command that needs arguments gets none, and a fault would hide it.
      raise(BareCommand, "add") if @parsed.bare?

      fault = unnamed_file || unnamed_match || address.refusal
      raise(UsageError, fault) if fault
    end

    def alibi_file
      @parsed.alibi_files.first.to_s
    end

    def address
      MatchAddress.new(@parsed.values("match").first.to_s)
    end

    def option(name)
      @parsed.values(name).first
    end

    def input?
      !@parsed.flag?("no-input")
    end

    private def unnamed_file
      return unless @parsed.alibi_files.empty?

      "alibi add needs the alibi file and the match to write an alibi for: write alibi add FILE.kdl PATH:LINE"
    end

    private def unnamed_match
      return unless @parsed.values("match").empty?

      "alibi add needs the match to write an alibi for: write alibi add #{FileWord.new(alibi_file)} PATH:LINE, with " \
        "the path and the line that alibi #{FileWord.new(alibi_file)} prints for the match"
    end
  end
end
