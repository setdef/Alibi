# frozen_string_literal: true

module Alibi
  module FormatOneFile
    ANSWERS = {
      tried: "Moved the call into a job.",
      evidence: "Issue #12.",
      unfixable: "The gem has no other entry point.",
      reason: "Waits on #12.",
    }.freeze
    CHANGED = "something other than Alibi changed the alibi file; undo that change"
    public_constant(:ANSWERS, :CHANGED)

    def assert_error(message, text)
      error = assert_raises(Error) { AlibiFile.parse(text) }

      assert_equal(message, error.message)
    end

    def resealed(text)
      Seal.new(yield(above(text))).sealed
    end

    def above(text)
      text.sub(/^seal .*\n\z/, "")
    end

    def written
      Formats.one.write(alibi_file)
    end

    def alibi_file
      alibis = [
        alibi("x # TODO", ANSWERS),
        alibi("y # TODO # TODO", ANSWERS.merge(reason: "One of two."), occurrence: 1),
        alibi("y # TODO # TODO", ANSWERS.merge(reason: "Two of two."), occurrence: 2),
      ]
      AlibiFile.new(glob: Glob.new("lib/**/*.rb"), pattern: Pattern.new("TODO"), alibis:, about: "Every TODO waits.")
    end

    def alibi(snippet, answers, occurrence: nil)
      AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Snippet.new(snippet), answers:, occurrence:)
    end
  end
end
