# frozen_string_literal: true

require "init_fixtures"

module Alibi
  class CommandLineInitCheckRefusalsTest < Minitest::Test
    include InitFixtures

    def test_a_pattern_that_ruby_cannot_match_in_linear_time_is_refused_as_a_check_refuses_it
      assert_equal(2, pattern_with("(a)\\1"))
      assert_match(
        %r{\Aalibi: Ruby can't match the pattern /\(a\)\\1/ in linear time, so it could hang Alibi\.},
        @err.string
      )
      assert_empty(Dir.children(@folder))
    end

    def test_a_pattern_that_can_match_empty_text_is_refused_as_a_check_refuses_it
      assert_equal(2, pattern_with("a*"))
      assert_match(
        %r{\Aalibi: the pattern /a\*/ can match empty text, so it would match at every position},
        @err.string
      )
    end

    def test_a_pattern_of_no_text_is_refused_as_a_pattern_that_can_match_empty_text
      assert_equal(2, pattern_with(""))
      assert_includes(@err.string, "can match empty text")
    end

    def test_a_pattern_that_is_not_a_regexp_is_refused
      assert_equal(2, pattern_with("("))
      assert_match(/\Aalibi: the pattern isn't a valid Ruby regexp: /, @err.string)
    end

    def test_an_absolute_glob_is_refused_as_a_check_refuses_it
      assert_equal(2, glob_with("/etc/*"))
      assert_equal(%(alibi: the glob "/etc/*" is absolute: write it from the folder where Alibi runs\n), @err.string)
    end

    def test_a_glob_with_a_dot_dot_segment_is_refused_as_a_check_refuses_it
      assert_equal(2, glob_with("../x/*"))
      assert_equal(
        %(alibi: the glob "../x/*" has a ".." segment: keep it inside the folder where Alibi runs\n),
        @err.string
      )
    end

    def test_a_glob_that_matches_no_file_of_the_project_is_refused_as_a_check_refuses_it
      assert_equal(2, glob_with("src/**/*.ts"))
      assert_equal(
        "alibi: the glob \"src/**/*.ts\" matches no file under the folder where Alibi runs: " \
          "run Alibi at the top of the project if this folder isn't it, or check the glob for a typo\n",
        @err.string
      )
    end

    def test_a_glob_or_a_pattern_that_a_check_refuses_writes_nothing_and_asks_nothing
      launch = RecordingLaunch.new

      assert_equal(2, run_with("init", "todo.kdl", "--files", "src/*", "--pattern", "x", terminal: true, launch:))
      assert_empty(launch.started)
      assert_empty(Dir.children(@folder))
    end

    private def pattern_with(pattern)
      run_with("init", "todo.kdl", "--files", "lib/**/*.rb", "--pattern", pattern, "--about-file", "-")
    end

    private def glob_with(glob)
      run_with("init", "todo.kdl", "--files", glob, "--pattern", "TODO", "--about-file", "-")
    end
  end
end
