# frozen_string_literal: true

module Alibi
  class Addition
    ISSUES = "nothing was written: report this at https://github.com/setdef/Alibi/issues, with the alibi file and " \
      "the file of the match"
    private_constant(:ISSUES)

    def initialize(alibi_file, alibi, match, name)
      @alibi_file = alibi_file
      @alibi = alibi
      @match = match
      @name = name
      freeze
    end

    def alibi_file
      @alibi_file.adding(@alibi)
    end

    def said
      "the alibi #{alibi_file.name_of(@alibi)} for #{@match.address} to #{@name}"
    end

    def check(before, after)
      refuse("doesn't excuse it") unless after.alibis_at(@match.address).one?
      # An alibi's claim depends on its own path, snippet, and occurrence alone, so the new alibi changes no other's.
      # One match fewer fails, the one the new alibi excuses, and the same alibis fail as before.
      return if after.matches_failed == before.matches_failed - 1 && after.alibis_failed == before.alibis_failed

      refuse("changes what the other alibis excuse")
    end

    private def refuse(what)
      raise(Error, "the alibi that alibi add made for #{@match.address} #{what}, so #{ISSUES}")
    end
  end
end
