# frozen_string_literal: true

require "test_helper"

class GlobBracesTest < Minitest::Test
  # Globs with braces in every place, and paths that tell their readings apart.
  BRACED = <<~'GLOBS'.split("\n")
    a
    {a,b}
    {a}
    {}x
    {,lib/**/}*.rb
    {a,{b,c}}d
    {a,b}{c,d}
    a}{b,c}
    {a
    a{b
    }{
    {a,b}{c
    {a,{b,c}
    a\{b,c}
    {a\,b,c}
    {a\}b,c}
    [{]x
    {lib,vendor/gem}/*
    {a,b}}
  GLOBS
  PATHS = <<~PATHS.split("\n")
    a
    b
    c
    x
    ad
    cd
    ac
    a}b
    a{b,c}
    a,b
    {a
    a{b
    [x
    }
    a.rb
    lib/a/b.rb
    lib/x
    vendor/gem/x
    a}
    {x
  PATHS
  private_constant(:BRACED, :PATHS)

  def test_braces_stand_for_what_file_fnmatch_reads_them_as
    flags = File::FNM_PATHNAME | File::FNM_EXTGLOB | File::FNM_DOTMATCH

    BRACED.each do |glob|
      assert_equal(PATHS.select { |path| File.fnmatch?(glob, path, flags) }, select(glob, *PATHS), glob)
    end
  end

  TOO_MANY = "has more than 100 `{`, or braces that stand for more than 1000 patterns: give it fewer braces and choices"
  private_constant(:TOO_MANY)

  def test_braces_that_stand_for_more_than_1000_patterns_are_an_error
    text = "{a,b}" * 10

    error = assert_raises(Alibi::Error) { Alibi::Glob.new(text) }

    assert_equal("the glob #{text.inspect} #{TOO_MANY}", error.message)
  end

  def test_braces_that_stand_for_a_million_million_patterns_are_refused_without_building_them
    assert_raises(Alibi::Error) { Alibi::Glob.new("{a,b}" * 40) }
  end

  def test_more_than_100_openings_are_an_error_however_few_patterns_they_stand_for
    assert_raises(Alibi::Error) { Alibi::Glob.new("#{'{' * 101}a#{'}' * 101}") }
    assert_equal(["a"], select("#{'{' * 100}a#{'}' * 100}", "a"))
  end

  def test_braces_that_stand_for_1000_patterns_are_a_glob
    assert_equal(["999"], select("{0,1,2,3,4,5,6,7,8,9}" * 3, "999"))
  end

  private def select(glob, *paths)
    Alibi::Glob.new(glob).select(paths)
  end
end
