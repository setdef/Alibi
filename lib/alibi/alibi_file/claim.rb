# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Claim
      STALE = "matches nothing: remove it, or bring its path and snippet up to date"
      private_constant(:STALE)

      def initialize(name, path, snippet, occurrence)
        @name = name
        @path = path
        @snippet = snippet
        @occurrence = occurrence
        freeze
      end

      def on(file, excuses)
        lines, again = file.places(@snippet)
        return excuses.failed("#{@path}: #{@name} #{STALE}") unless lines

        # An alibi excuses one place, so it never picks one of several.
        again ? excuses.failed(ambiguous(lines, again)) : hold(file, lines, excuses)
      end

      private def hold(file, lines, excuses)
        matches = SnippetMatches.new(file.matches_within(lines), @occurrence)
        matches.claim(excuses, "#{@name} on #{LineSpan.new(lines)}") { |why| none(lines, why) }
      end

      private def ambiguous(lines, again)
        why = "its snippet occurs here and again on line #{again.begin}: copy lines from around its match into the " \
          "snippet until it occurs once"
        none(lines, why)
      end

      private def none(lines, why)
        "#{@path}:#{lines.begin}: #{@name} excuses no match, since #{why}"
      end
    end
  end
end
