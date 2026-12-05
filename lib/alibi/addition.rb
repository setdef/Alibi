# frozen_string_literal: true

module Alibi
  class Addition
    ISSUES = "nothing was written: report this at https://github.com/setdef/Alibi/issues, with the alibi file and " \
      "the file of the match"
    private_constant(:ISSUES)

    def initialize(before, after)
      @before = before
      @after = after
      freeze
    end

    def check(match)
      address = match.address
      raise(Error, refused(address, "doesn't excuse it")) unless @after.alibis_at(address).one?
      raise(Error, refused(address, "changes what the other alibis excuse")) unless others_as_they_were?
    end

    private def others_as_they_were?
      # An alibi's claim depends on its own path, snippet, and occurrence alone, so the new alibi changes no other's.
      # One match fewer fails, the one the new alibi excuses, and the same alibis fail as before.
      @after.matches_failed == @before.matches_failed - 1 && @after.alibis_failed == @before.alibis_failed
    end

    private def refused(address, what)
      "the alibi that alibi add made for #{address} #{what}, so #{ISSUES}"
    end
  end
end
