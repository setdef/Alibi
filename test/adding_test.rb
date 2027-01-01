# frozen_string_literal: true

require "add_fixtures"

module Alibi
  class AddingTest < Minitest::Test
    include AddFixtures

    def test_writes_the_alibi_and_says_which_it_added_and_the_command_that_checks_it
      assert_equal(0, adding.run)
      assert_equal(Formats.one.write(alibi_file(alibi(SNIPPET))), written)
      assert_equal(
        "added the alibi #{AlibiIds.id(SNIPPET)} for lib/a.rb:1:20 to todo.kdl; to check it, run alibi todo.kdl\n",
        @out.string
      )
    end

    def test_says_nothing_and_writes_nothing_for_an_alibi_file_that_does_not_exist
      request = AddRequest.new(UsageSpec.new.read(["add", "none.kdl", "lib/a.rb:1", *answer_flags]))
      error = assert_raises(Error) { adding(request).run }

      assert_includes(error.message, "none.kdl doesn't exist: write it first with alibi init")
      assert_empty(@out.string)
    end

    private def adding(request = AddRequest.new(UsageSpec.new.read(["add", "todo.kdl", "lib/a.rb:1", *answer_flags])))
      locating = Locating.new(folder: @folder, project: @projects)
      asking = Asking.new(stdin: StringIO.new, terminal: false, folder: @folder)
      Adding.new(request, locating:, asking:, out: @out)
    end
  end
end
