# frozen_string_literal: true

require "test_helper"

module Alibi
  class GlobDoubleStarsTest < Minitest::Test
    FACT = "leaves out the files in deeper folders, since `**` matches any number of folders only as a whole name " \
      "with a `/` after it"
    CORRECTED = <<~GLOBS.split("\n").map(&:split)
      lib/** lib/**/*
      ** **/*
      lib/**.rb lib/**/*.rb
      lib/**a*.rb lib/**/*a*.rb
      **test/a.rb **/*test/a.rb
      **/** **/**/*
    GLOBS
    UNCLEAR = %w[lib** lib/a**/b.rb lib/*** ***/a.rb lib/a**.rb lib/**a**].freeze
    CLEAR = ["**/*", "lib/**/*.rb", "**/**/a", "x\\**", "[**]", "lib/[*]*", "*[a]*", "lib/**/", "{**", "a*b*"].freeze
    private_constant(:FACT, :CORRECTED, :UNCLEAR, :CLEAR)

    def test_a_glob_that_shows_what_was_meant_is_refused_with_the_glob_to_write
      CORRECTED.each do |text, corrected|
        assert_equal(
          "the glob #{text.inspect} #{FACT}: write #{corrected.inspect} in place of #{text.inspect}", refusal(text)
        )
      end
    end

    def test_the_glob_to_write_is_one_that_is_not_refused_and_matches_in_deeper_folders
      CORRECTED.each do |text, corrected|
        files = ["lib/x/ya.rb", "x/ytest/a.rb"]

        refute_empty(Glob.new(corrected).alternatives.select(files), text)
      end
    end

    def test_a_glob_that_does_not_show_what_was_meant_is_refused_with_an_example
      UNCLEAR.each do |text|
        assert_equal(
          "the glob #{text.inspect} #{FACT}: write `**/` where folders go and `*` for part of a name, as in " \
            '"lib/**/a*.rb"',
          refusal(text)
        )
      end
    end

    def test_one_alternative_is_enough_and_the_remedy_is_about_that_one
      assert_equal(
        "the glob \"{a.rb,lib/**}\" #{FACT}: write \"lib/**/*\" in place of \"lib/**\"",
        refusal("{a.rb,lib/**}")
      )
      assert_includes(refusal("lib/*{*,a}"), 'write "lib/**/*" in place of "lib/**"')
    end

    def test_every_other_star_is_allowed
      CLEAR.each { |text| assert_instance_of(Glob::Alternatives, Glob.new(text).alternatives, text) }
    end

    private def refusal(text)
      error = assert_raises(Glob::Fault, text) { Glob.new(text).alternatives }
      error.message
    end
  end
end
