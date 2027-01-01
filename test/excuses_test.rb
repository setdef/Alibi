# frozen_string_literal: true

require "test_helper"

module Alibi
  class ExcusesTest < Minitest::Test
    def test_gives_itself_back_from_each_thing_an_alibi_tells_it
      excuses = Excuses.new(Advice.new(nil))
      match = Match.new(path: "lib/a.rb", line: 1, text: "x # TODO")

      assert_same(excuses, excuses.excused(match, "the alibi b819d75"))
      assert_same(excuses, excuses.failed("lib/a.rb: no"))
      id = Id.new(path: "lib/a.rb", snippet: Snippet.new("x"), occurrence: nil)

      assert_same(excuses, excuses.stale(id))
    end
  end
end
