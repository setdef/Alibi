# frozen_string_literal: true

require "add_fixtures"

# `AddingMatch#add`, which writes an alibi and says what it did, for a command that prints in its own way, and for the
# next match of a walk.
class AddingMatchTest < Minitest::Test
  include AddFixtures

  def test_writes_the_alibi_and_answers_what_it_says_without_printing_anything
    said, = adding_match.add(excusing)

    assert_equal("added the alibi #{AlibiIds.id(SNIPPET)} for lib/a.rb:1:20 to todo.kdl", said)
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))), written)
    assert_empty(@out.string)
  end

  def test_answers_the_excusing_that_follows_the_alibi_it_wrote_which_has_no_match_with_that_alibi_left
    _, following = adding_match.add(excusing)

    addresses = following.unexcused.to_enum(:each).map { |match, _left| match.address }

    assert_equal(%w[lib/a.rb:5:11 lib/a.rb:5:18], addresses)
  end

  def test_says_the_alibi_by_the_digits_that_tell_it_apart_from_the_alibis_that_are_in_the_file_with_it
    @projects = MemoryProject.new(["lib/queue.rb", "retries = 3 # TODO(#2420)\nretries = 3 # TODO(#3163)\n"])
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(queue_alibi("retries = 3 # TODO(#3163)"))))
    said, = adding_match(address: "lib/queue.rb:1").add(excusing)

    assert_equal("added the alibi 2fea7698 for lib/queue.rb:1:15 to todo.kdl", said)
  end

  def test_asks_nothing_and_writes_nothing_for_a_question_with_no_answer
    asking = Alibi::Asking.new(stdin: StringIO.new, terminal: false, folder: @folder)
    before = written
    error = assert_raises(Alibi::Error) { adding_match(asking:, flags: []).add(excusing) }

    assert_includes(error.message, "Question 1 of 4, `tried`, has no answer yet")
    assert_equal(before, written)
  end

  private def excusing
    Alibi::Locating.new(folder: @folder, projects: @projects).excusing("todo.kdl")
  end

  private def queue_alibi(snippet)
    Alibi::AlibiFile::Alibi.new(
      path: "lib/queue.rb", snippet: Alibi::Snippet.new(snippet), answers: ANSWERS.merge(reason: "Another reason.")
    )
  end

  private def adding_match(
    address: "lib/a.rb:1",
    flags: answer_flags,
    asking: Alibi::Asking.new(stdin: StringIO.new, terminal: false, folder: @folder)
  )
    request = Alibi::AddRequest.new(Alibi::UsageSpec.new.read(["add", "todo.kdl", address, *flags]))
    Alibi::AddingMatch.new(request, asking:)
  end
end
