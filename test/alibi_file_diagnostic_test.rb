# frozen_string_literal: true

require "test_helper"

# How an alibi file's syntax error reads: ferro-kdl's message for the first fault, and where it starts.
class AlibiFileDiagnosticTest < Minitest::Test
  def test_says_the_message_of_the_first_fault_and_its_line_and_column_from_one
    text = "a\nb 1.\n"
    error = failure(text, [fault(text, 4...6, "Non-digit character")])

    assert_equal("Non-digit character (2:3)", diagnostic(error))
  end

  def test_counts_the_column_in_characters_and_not_bytes
    text = "é\n日本 1.\n"

    assert_equal("m (2:4)", diagnostic(failure(text, [fault(text, 10...12, "m")])))
  end

  def test_says_only_the_first_of_several_faults
    text = "node {\n"
    error = failure(text, [fault(text, 5...6, "No closing '}'"), fault(text, 6...7, "Closing '}' was not found")])

    assert_equal("No closing '}' (1:6)", diagnostic(error))
  end

  def test_puts_a_fault_at_the_end_of_a_text_with_no_final_line_break_on_its_last_line
    text = "a\nnode ("

    assert_equal("m (2:7)", diagnostic(failure(text, [fault(text, 8...8, "m")])))
  end

  def test_says_the_message_of_the_error_for_a_fault_without_one
    text = "a 1."

    assert_equal("Failed to parse KDL document (1:3)", diagnostic(failure(text, [fault(text, 2...4, nil)])))
  end

  def test_says_the_message_of_the_error_when_it_has_no_fault
    assert_equal("Failed to parse KDL document", diagnostic(failure("a", [])))
  end

  private def diagnostic(error)
    Alibi::AlibiFile::Diagnostic.new(error).to_s
  end

  private def failure(text, faults)
    Ferro::Kdl::KdlError.new(input: text, diagnostics: faults)
  end

  private def fault(text, span, message)
    Ferro::Kdl::KdlDiagnostic.new(input: text, span:, message:, label: nil, help: nil, severity: :Error)
  end
end
