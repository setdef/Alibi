# frozen_string_literal: true

require "sealed_text"

# Alibi files in format 1 written as text, for the tests of what the parser reads and refuses in an `alibi` node. The
# seal is the one Alibi would write for the text, so that the parser reaches the node.
module AlibiSource
  HEAD = <<~KDL
    files "lib/**/*.rb"
    pattern #"TODO\\b"#
  KDL
  OTHERS = <<~KDL.gsub(/^/, "  ")
    id "0000000"
    tried "Tried it."
    evidence "Evidence."
    unfixable "Unfixable."
  KDL
  public_constant(:HEAD, :OTHERS)

  # An alibi file with one alibi, for "a", that has the given body, and the `id` and the answers that the body leaves to
  # the format.
  def alibi(body)
    SealedText.nodes("#{HEAD}alibi \"a\" {\n#{OTHERS}  #{body}\n}\n")
  end

  def assert_error(message, source)
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(source) }

    assert_equal(message, error.message)
  end
end
