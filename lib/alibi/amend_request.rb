# frozen_string_literal: true

module Alibi
  class AmendRequest
    def initialize(parsed)
      @parsed = parsed
      freeze
    end

    def asked?
      @parsed.amend?
    end

    def writing(locating:, asking:, out:)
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

    def alibi_file
      @parsed.alibi_files.first.to_s
    end

    def id
      @parsed.values("id").first.to_s
    end

    def option(name)
      @parsed.values(name).first
    end

    def input?
      !@parsed.flag?("no-input")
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
