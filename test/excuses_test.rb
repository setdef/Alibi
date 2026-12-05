# frozen_string_literal: true

require "test_helper"

# What Excuses gives back, so that an alibi can tell it one thing after another.
class ExcusesTest < Minitest::Test
  def test_gives_itself_back_from_each_thing_an_alibi_tells_it
    excuses = Alibi::Excuses.new(Alibi::Advice.new(by_hand, nil))
    match = Alibi::Match.new(path: "lib/a.rb", line: 1, text: "x # TODO")

    assert_same(excuses, excuses.excused(match, "the alibi b819d75"))
    assert_same(excuses, excuses.failed("lib/a.rb: no"))
    id = Alibi::Id.new(path: "lib/a.rb", snippet: Alibi::Snippet.new("x"), occurrence: nil)

    assert_same(excuses, excuses.stale(id))
  end

  private def by_hand
    Alibi::AlibiFile.new(glob: Alibi::Glob.new("lib/**/*.rb"), pattern: Alibi::Pattern.new("TODO"))
  end
end
