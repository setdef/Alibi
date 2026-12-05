# frozen_string_literal: true

require "alibi_ids"
require "format_one_file"
require "test_helper"

# What the check refuses in an alibi file that says it is in a format: a seal that something other than Alibi broke, an
# ID that isn't the alibi's, and a format that this Alibi doesn't read.
class FormatOneRefusalsTest < Minitest::Test
  include FormatOneFile

  STORED_ID = /^    id "(\h+)"$/
  private_constant(:STORED_ID)

  def test_a_seal_that_does_not_match_is_an_error
    assert_error("the seal doesn't match the text above it: #{CHANGED}", written.sub("Issue #12.", "Issue #13."))
  end

  def test_a_cr_added_before_a_crlf_breaks_the_seal_since_it_adds_a_line_to_the_answer
    text = written.sub("Issue #12.\n", "Issue #12.\r\r\n")

    assert_error("the seal doesn't match the text above it: #{CHANGED}", text)
  end

  def test_a_seal_that_is_not_the_last_line_is_an_error
    assert_error("the seal isn't the last line: #{CHANGED}", "#{written}// A comment.\n")
  end

  def test_a_file_in_format_one_with_no_seal_is_an_error
    assert_error("the alibi file has `format 1` and no seal: #{CHANGED}", above(written))
  end

  def test_a_second_seal_is_an_error
    assert_error("more than one `seal` node: keep one", resealed(written) { |text| "#{text}seal \"x\"\n\n" })
  end

  def test_an_id_that_is_not_the_alibis_id_is_an_error_that_names_the_alibi_by_its_path
    id = AlibiIds.id("x # TODO")
    text = resealed(written) { |above| above.sub(%(id "#{id}"), %(id "0000000")) }

    assert_error(%(alibi "lib/a.rb": its `id` is "0000000", where Alibi writes "#{id}": #{CHANGED}), text)
  end

  def test_an_id_needs_the_digits_the_check_shows
    id = AlibiIds.id("x # TODO")
    text = resealed(written) { |above| above.sub(%(id "#{id}"), %(id "#{AlibiIds.digest('x # TODO')}")) }

    assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(text) }
  end

  def test_the_id_of_each_alibi_is_checked_not_only_the_first
    written.scan(STORED_ID).flatten.each { |id| assert_id_refused(written, id, "0000000") }
  end

  def test_the_id_of_each_of_two_equal_alibis_is_checked
    id = AlibiIds.id("x # TODO")

    [0, 1].each do |index|
      wrong = %(    id "0000000")
      text = resealed(twins) { |above| above.gsub(STORED_ID).with_index { |line, at| (at == index) ? wrong : line } }

      assert_error(%(alibi "lib/a.rb": its `id` is "0000000", where Alibi writes "#{id}": #{CHANGED}), text)
    end
  end

  def test_an_id_in_capitals_is_not_the_alibis_id
    id = AlibiIds.id("x # TODO")
    text = resealed(written) { |above| above.sub(%(id "#{id}"), %(id "#{id.upcase}")) }

    assert_error(%(alibi "lib/a.rb": its `id` is "#{id.upcase}", where Alibi writes "#{id}": #{CHANGED}), text)
  end

  def test_an_id_that_a_collision_lengthened_is_checked_at_the_length_the_check_shows
    ids = collided.scan(STORED_ID).flatten

    assert_equal([8, 8], ids.map(&:size))
    ids.each { |id| assert_id_refused(collided, id, id[0, 7]) }
    Alibi::AlibiFile.parse(collided)
  end

  def test_an_alibi_with_no_id_is_an_error_that_names_the_alibi_by_its_path
    text = resealed(written) { |above| above.sub(/^    id "\h+"\n/, "") }

    assert_error(%(alibi "lib/a.rb": no `id` node: add one, with the alibi's ID), text)
  end

  def test_an_alibi_with_two_ids_is_an_error_that_names_the_alibi_by_its_path
    text = resealed(written) { |above| above.sub(/^    id "\h+"\n/) { |line| "#{line}#{line}" } }

    assert_error(%(alibi "lib/a.rb": more than one `id` node: keep one), text)
  end

  def test_a_blank_answer_is_an_error_whichever_answer_it_is
    ANSWERS.each do |name, text|
      blanked = resealed(written) { |above| above.sub(text, "  ") }
      error = assert_raises(Alibi::Error) { Alibi::AlibiFile.parse(blanked) }

      assert_includes(error.message, "#{AlibiIds.called('x # TODO')} has a blank #{name}:")
    end
  end

  def test_a_newer_format_is_an_error_that_says_which_alibi_reads_it
    assert_error(
      "the alibi file is in format 2, newer than Alibi #{Alibi::VERSION} reads, which is format 1: read it with the " \
        "Alibi that wrote it, or a newer one",
      written.sub("format 1", "format 2")
    )
  end

  def test_a_format_that_is_not_a_positive_integer_is_an_error
    assert_error("the alibi file is in format 0, and there is none: Alibi writes format 1", "format 0\n")
    ['format "1"', "format 1.0", "format", "format 1 2"].each do |line|
      assert_error("give the `format` node one integer argument and nothing else", "#{line}\n")
    end
  end

  def test_a_second_format_node_is_an_error
    assert_error("more than one `format` node: keep one", "format 1\nformat 1\n")
  end

  # The text with the ID +id+ of one of its alibis written as +instead+, and sealed again.
  private def assert_id_refused(text, id, instead)
    sealed = resealed(text) { |above| above.sub(id, instead) }

    assert_error(%(alibi "lib/a.rb": its `id` is "#{instead}", where Alibi writes "#{id}": #{CHANGED}), sealed)
  end

  # Two alibis with one path, snippet, and occurrence, so with one ID, and each its own reason.
  private def twins
    alibis = %w[One. Uno.].map { |reason| alibi("x # TODO", ANSWERS.merge(reason:)) }
    glob = Alibi::Glob.new("lib/**/*.rb")
    Alibi::Formats.one.write(Alibi::AlibiFile.new(glob:, pattern: Alibi::Pattern.new("TODO"), alibis:, about: "A"))
  end

  # Two alibis whose IDs share their first seven digits, as test/alibi_id_lengths_test.rb has them.
  private def collided
    alibis = %w[x46196 x61974].map { |snippet| alibi(snippet, ANSWERS.merge(reason: "Why #{snippet}.")) }
    glob = Alibi::Glob.new("lib/**/*.rb")
    Alibi::Formats.one.write(Alibi::AlibiFile.new(glob:, pattern: Alibi::Pattern.new("TODO"), alibis:, about: "A"))
  end
end
