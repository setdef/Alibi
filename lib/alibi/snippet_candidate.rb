# frozen_string_literal: true

module Alibi
  class SnippetCandidate
    def initialize(texts, lines, turn = 0)
      @texts = texts
      @lines = lines
      @turn = turn
      freeze
    end

    def wider
      first = @lines.begin
      last = @lines.end
      # Goes past blank lines, which tell one place from another no better than the lines around them.
      SnippetCandidate.new(@texts, after? ? first..(@texts.after(last)) : (@texts.before(first))..last, @turn + 1)
    end

    def unique_in(index)
      # As few lines as possible, since an alibi goes stale only when its lines change, and stale alibis for unrelated
      # edits would teach people to renew one without reading its reason.
      once?(index) ? self : wider.unique_in(index)
    end

    def once?(index)
      return true if @lines == (1..(@texts.count))

      index.places(Snippet.new(@texts.text(@lines))).one?
    end

    def snippet
      Snippet.new(@texts.text(@lines))
    end

    def holds?(match)
      match.within?(@lines)
    end

    private def after?
      # Downward first, since suppressions such as `@ts-ignore` and Rust's attributes apply to what follows them.
      @texts.text_after?(@lines.end) && (@lines.begin <= 1 || @turn.even?)
    end
  end
end
