# frozen_string_literal: true

require "test_helper"

module Alibi
  class TemplateTest < Minitest::Test
    TEXT = "Why is the match necessary here?\nSay what a reader needs to know."
    private_constant(:TEXT)

    def test_has_room_for_the_answer_above_the_text_as_comment_lines
      assert_equal(<<~TEMPLATE, Template.new(TEXT).to_s)

        # Why is the match necessary here?
        # Say what a reader needs to know.
        #
        # Write the answer above these lines. Lines that start with # are dropped.
        # To stop and write nothing, leave the answer empty.
      TEMPLATE
    end

    def test_starts_with_the_answer_it_was_given_above_the_text_as_comment_lines
      assert_equal(<<~TEMPLATE, Template.new(TEXT, answer: "Tried A.\n  Then B.").to_s)
        Tried A.
          Then B.
        # Why is the match necessary here?
        # Say what a reader needs to know.
        #
        # Write the answer above these lines. Lines that start with # are dropped.
        # To stop and write nothing, leave the answer empty.
      TEMPLATE
    end

    def test_a_file_left_as_it_was_given_is_the_answer_it_was_given
      template = Template.new(TEXT, answer: "Tried A.\n  Then B.")

      assert_equal("Tried A.\n  Then B.", template.answer(template.to_s).to_s)
    end

    def test_a_blank_line_in_the_text_is_a_bare_comment_marker
      assert_includes(Template.new("First.\n\nSecond.").to_s, "# First.\n#\n# Second.\n")
    end

    def test_an_edited_file_is_an_answer_without_the_comment_lines_of_the_template
      template = Template.new(TEXT)
      answer = template.answer("Tried A.\n  # kept\n#{template.to_s.lines.drop(1).join}")

      assert_equal("Tried A.\n  # kept", answer.to_s)
    end

    def test_an_edited_file_that_is_still_the_template_is_an_empty_answer
      template = Template.new(TEXT)

      assert_predicate(template.answer(template.to_s), :empty?)
    end

    def test_the_error_for_an_edited_file_that_is_not_utf8_says_it_is_the_editors_file
      error = assert_raises(Error) { Template.new(TEXT).answer("\xFF") }

      assert_equal("the answer in the editor's file isn't UTF-8 text", error.message)
    end

    def test_shows_the_subject_as_a_comment_line_above_the_question
      template = Template.new(TEXT, subject: "lib/invoice.rb:2: def total # TODO")

      assert_equal(<<~TEMPLATE, template.to_s)

        # lib/invoice.rb:2: def total # TODO
        #
        # Why is the match necessary here?
        # Say what a reader needs to know.
        #
        # Write the answer above these lines. Lines that start with # are dropped.
        # To stop and write nothing, leave the answer empty.
      TEMPLATE
    end

    def test_starts_with_the_answer_it_was_given_above_the_subject
      template = Template.new(TEXT, answer: "Tried A.", subject: "alibi 0a916d4 lib/a.rb")

      assert_operator(template.to_s, :start_with?, "Tried A.\n# alibi 0a916d4 lib/a.rb\n#\n# Why is the match")
    end

    def test_shows_a_subject_from_a_project_file_as_one_comment_line_with_its_control_characters_escaped
      subject = "lib/a.rb:2: x\n!y\e]0;t\a\r\u2028z\u202E"
      comment = Template.new(TEXT, subject:).to_s.lines[1]

      assert_equal("# lib/a.rb:2: x\\x0A!y\\x1B]0;t\\x07\\x0D\\xE2\\x80\\xA8z\\xE2\\x80\\xAE\n", comment)
    end

    def test_a_subject_with_a_line_that_starts_like_an_answer_is_dropped_with_the_comment_lines
      template = Template.new(TEXT, subject: "x\nan answer?\r\nmore\u2028# not a comment")

      assert_predicate(template.answer(template.to_s), :empty?)
    end

    def test_a_file_left_as_it_was_given_is_the_answer_it_was_given_when_it_has_a_subject
      template = Template.new(TEXT, answer: "Tried A.", subject: "lib/a.rb:2: x")

      assert_equal("Tried A.", template.answer(template.to_s).to_s)
    end

    def test_marks_its_comment_lines_with_the_next_character_when_a_line_of_the_old_answer_starts_with_a_hash
      template = Template.new(TEXT, answer: "Tried A.\n# not a comment")

      assert_equal(<<~TEMPLATE, template.to_s)
        Tried A.
        # not a comment
        ; Why is the match necessary here?
        ; Say what a reader needs to know.
        ;
        ; Write the answer above these lines. Lines that start with ; are dropped.
        ; To stop and write nothing, leave the answer empty.
      TEMPLATE
    end

    def test_a_file_left_as_it_was_keeps_each_line_of_the_old_answer_that_starts_with_a_hash
      template = Template.new(TEXT, answer: "# not a comment\nTried A.\n#\n# Also not.", subject: "lib/a.rb:2: x")

      assert_equal("# not a comment\nTried A.\n#\n# Also not.", template.answer(template.to_s).to_s)
    end

    def test_drops_each_line_that_starts_with_the_character_it_marks_and_keeps_a_hash_when_it_marks_with_another
      template = Template.new(TEXT, answer: "# old")
      edited = "# old\n; dropped\nNew.\n# kept too\n#{template.to_s.lines.drop(1).join}"

      assert_equal("# old\nNew.\n# kept too", template.answer(edited).to_s)
    end

    def test_marks_with_another_character_when_the_subject_starts_with_a_hash
      template = Template.new(TEXT, subject: "#tmp/a.rb:2: x")

      assert_equal("\n; #tmp/a.rb:2: x\n;\n; Why is the match necessary here?\n", template.to_s.lines.first(4).join)
    end

    def test_refuses_an_old_answer_that_has_a_line_for_each_character_it_could_mark_with
      answer = "# line\n; line\n@ line\n! line\n$ line\n% line\n^ line\n& line\n| line\n: line"

      assert_raises(NoCommentCharacter) { Template.new(TEXT, answer:) }
    end

    def test_has_no_subject_line_when_it_has_no_subject
      assert_equal(Template.new(TEXT).to_s, Template.new(TEXT, subject: "").to_s)
    end
  end
end
