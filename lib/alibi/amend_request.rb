# frozen_string_literal: true

# A class loads after the modules it includes, and `alibi.rb` loads files in the order of their names.
require_relative("names_alibi_file")
require_relative("takes_answers")

module Alibi
  class AmendRequest
    include NamesAlibiFile
    include TakesAnswers

    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def asked?
      @parsed.amend?
    end

    def writing(locating, asking, out)
      Amending.new(self, locating:, asking:, out:)
    end

    def refuse_incomplete
      # `alibi amend --help` asks for the help, which needs no alibi file.
      return unless @parsed.amend? && !@parsed.flag?("help")
      # clig.dev asks for concise help when a command that needs arguments gets none, and a fault would hide it.
      raise(BareCommand, "amend") if @parsed.bare?

      fault = unnamed_file || unnamed_id
      raise(UsageError, fault) if fault
    end

    def id
      @parsed.values("id").first.to_s
    end

    private def unnamed_file
      return unless @parsed.alibi_files.empty?

      "alibi amend needs the alibi file and the alibi to amend: write alibi amend FILE.kdl ID"
    end

    private def unnamed_id
      return unless @parsed.values("id").empty?

      "alibi amend needs the alibi to amend: write alibi amend #{FileWord.new(alibi_file)} ID, with the ID that a " \
        "message about the alibi shows"
    end
  end
end
