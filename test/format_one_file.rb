# frozen_string_literal: true

# An alibi file in format 1, as Alibi writes it, with three alibis for lib/a.rb, and what the tests of reading one need:
# the text with a change that only something that reads Alibi's source could seal again, and the error a text gets.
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
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(text) }

    assert_equal(message, error.message)
  end

  # The text above the seal of +text+, changed by the block and sealed again.
  def resealed(text)
    Alibi::Seal.new(yield(above(text))).sealed
  end

  def above(text)
    text.sub(/^seal .*\n\z/, "")
  end

  def written
    Alibi::Formats.one.write(alibi_file)
  end

  def alibi_file
    alibis = [
      alibi("x # TODO", ANSWERS),
      alibi("y # TODO # TODO", ANSWERS.merge(reason: "One of two."), occurrence: 1),
      alibi("y # TODO # TODO", ANSWERS.merge(reason: "Two of two."), occurrence: 2),
    ]
    Alibi::AlibiFile.new(
      glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), alibis:, about: "Every TODO waits."
    )
  end

  def alibi(snippet, answers, occurrence: nil)
    Alibi::AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Alibi::Snippet.new(snippet), answers:, occurrence:)
  end
end
