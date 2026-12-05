# frozen_string_literal: true

# A class loads after the modules it includes, and `alibi.rb` loads files in the order of their names.
require_relative("names_alibi_file")
require_relative("takes_answers")

module Alibi
  class AddRequest
    include NamesAlibiFile
    include TakesAnswers

    def initialize(parsed, match: nil)
      @parsed = parsed
      @match = match
      freeze
    end

    def asked?
      @parsed.add?
    end

    def writing(locating, asking, out)
      return Walking.new(self, locating:, asking:, out:) if walk?

      Adding.new(self, locating:, asking:, out:)
    end

    def refuse_incomplete
      # `alibi add --help` asks for the help, which needs no alibi file.
      return unless @parsed.add? && !@parsed.flag?("help")
      # clig.dev asks for concise help when a command that needs arguments gets none, and a fault would hide it.
      raise(BareCommand, "add") if @parsed.bare?

      fault = unnamed_file || (walk? ? AnswerFlags.new(@parsed).refusal(alibi_file) : address.refusal)
      raise(UsageError, fault) if fault
    end

    def address
      MatchAddress.new(@match || @parsed.values("match").first.to_s)
    end

    def walk?
      !@match && @parsed.values("match").empty?
    end

    def at(match)
      AddRequest.new(@parsed, match:)
    end

    private def unnamed_file
      return unless @parsed.alibi_files.empty?

      "alibi add needs the alibi file to add alibis to: write alibi add FILE.kdl PATH:LINE for one match, or " \
        "alibi add FILE.kdl to walk each match with no alibi"
    end
  end
end
