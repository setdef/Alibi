# frozen_string_literal: true

# Alibi files written as text, for the tests of what the parser reads and refuses in an `alibi` node.
module AlibiSource
  HEAD = <<~KDL
    files "lib/**/*.rb"
    pattern #"TODO\\b"#
  KDL
  public_constant(:HEAD)

  # An alibi file with one alibi, for "a", that has the given body.
  def alibi(body)
    "#{HEAD}alibi \"a\" {\n  #{body}\n}\n"
  end

  def assert_error(message, source)
    error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(source) }

    assert_equal(message, error.message)
  end
end
