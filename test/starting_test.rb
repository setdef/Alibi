# frozen_string_literal: true

require "test_helper"

class StartingTest < Minitest::Test
  EXAMPLE = <<~KDL
    // Bans TODO.
    files "lib/**/*.rb"
    pattern #"TODO"#
  KDL
  private_constant(:EXAMPLE)

  # Has the one example that a test of Starting needs, as Surroundings has the examples that come with Alibi.
  class Surroundings
    def example(name)
      raise(Alibi::Error, "no example is named #{name}") unless name == "todo-never"

      Alibi::Example.new(name, EXAMPLE)
    end
  end
  private_constant(:Surroundings)

  def test_begins_with_the_glob_and_the_pattern_of_the_flags_and_has_no_about_when_there_is_no_example
    starting = starting(files: ["src/*"], pattern: ["x"])

    assert_equal(["src/*", "x"], [starting.glob.to_s, starting.pattern.source])
    assert_nil(starting.about)
  end

  def test_begins_with_the_glob_the_pattern_and_the_about_of_the_example
    starting = starting(example: ["todo-never"])

    assert_equal(["lib/**/*.rb", "TODO", "Bans TODO."], [starting.glob.to_s, starting.pattern.source, starting.about])
  end

  def test_a_glob_from_the_flags_replaces_the_glob_of_the_example_and_nothing_replaces_its_pattern
    starting = starting(example: ["todo-never"], files: ["test/**/*.rb"])

    assert_equal(["test/**/*.rb", "TODO"], [starting.glob.to_s, starting.pattern.source])
  end

  def test_an_example_that_the_surroundings_do_not_have_is_an_error
    error = assert_raises(Alibi::Error) { starting(example: ["nope"]) }

    assert_equal("no example is named nope", error.message)
  end

  def test_has_no_glob_and_no_pattern_when_the_command_line_has_neither_flag_nor_example_which_a_request_refuses_first
    begun = starting

    assert_equal("", begun.glob.to_s)
    assert_raises(Alibi::Error) { begun.pattern }
  end

  private def starting(**flags)
    parsed = Alibi::ParsedCommandLine.new(command: "init", flags:, files_before_separator: ["a.kdl"])
    Alibi::Starting.new(Alibi::InitRequest.new(parsed), Surroundings.new)
  end
end
