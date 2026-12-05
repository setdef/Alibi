# frozen_string_literal: true

require "add_fixtures"

# `Adding#add`, which writes an alibi and says what it did, for a command that prints in its own way.
class AddingTest < Minitest::Test
  include AddFixtures

  def test_writes_the_alibi_and_answers_what_it_says_without_printing_anything
    said = adding.add

    assert_equal("added the alibi #{AlibiIds.id(SNIPPET)} for lib/a.rb:1:20 to todo.kdl", said)
    assert_equal(Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))), written)
    assert_empty(@out.string)
  end

  private def adding
    request = Alibi::AddRequest.new(Alibi::UsageSpec.new.read(["add", "todo.kdl", "lib/a.rb:1", *answer_flags]))
    locating = Alibi::Locating.new(folder: @folder, projects: @projects)
    asking = Alibi::Asking.new(stdin: StringIO.new, terminal: false, folder: @folder)
    Alibi::Adding.new(request, locating:, asking:, out: @out)
  end
end
