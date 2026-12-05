# frozen_string_literal: true

require "format_one_file"
require "test_helper"

# An alibi file's about is required in format 1, and Alibi refuses one that is blank once whitespace is trimmed.
class AlibiFileAboutTest < Minitest::Test
  include FormatOneFile

  BLANK = "the alibi file has a blank about: say what the alibi file bans, and why the project bans it"
  BLANKS = ["", " ", "\n  \t\n", " 　", " "].freeze
  private_constant(:BLANK, :BLANKS)

  def test_a_blank_about_is_an_error_as_a_blank_answer_is
    BLANKS.each do |about|
      error = assert_raises(Alibi::Error) { alibi_file_with(about) }

      assert_equal(BLANK, error.message)
    end
  end

  def test_an_about_with_a_word_in_it_is_fine
    assert_instance_of(Alibi::AlibiFile, alibi_file_with("  Every TODO waits.\n"))
  end

  def test_no_about_is_fine_for_an_alibi_file_that_has_only_a_glob_and_a_pattern
    assert_instance_of(Alibi::AlibiFile, alibi_file_with(nil))
  end

  def test_reading_a_file_in_format_one_with_a_blank_about_is_an_error
    blank = resealed(written) { |above| above.sub("Every TODO waits.", "  ") }

    assert_error(BLANK, blank)
  end

  private def alibi_file_with(about)
    Alibi::AlibiFile.new(glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"), about:)
  end
end
