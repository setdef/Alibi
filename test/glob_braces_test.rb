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

  def test_braces_that_stand_for_more_than_1000_alternatives_are_an_error
    assert_equal(
      "the glob #{('{a,b}' * 10).inspect} has braces that stand for more than 1000 alternatives: " \
        "write a glob with fewer",
      refusal("{a,b}" * 10)
    )
  end

  def test_braces_that_stand_for_a_million_million_alternatives_are_refused_without_building_them
    assert_includes(refusal("{a,b}" * 40), "more than 1000 alternatives")
  end

  def test_more_than_100_openings_are_an_error_however_few_alternatives_they_stand_for
    text = "#{'{' * 101}a#{'}' * 101}"

    assert_equal("the glob #{text.inspect} has more than 100 `{`: write a glob with fewer", refusal(text))
    assert_equal(["a"], select("#{'{' * 100}a#{'}' * 100}", "a"))
  end

  # A list reads no project, so the glob of an alibi file that it lists costs it nothing, however many it stands for.
  def test_a_glob_is_a_glob_until_something_asks_for_its_alternatives
    assert_equal("{a,b}" * 40, Alibi::Glob.new("{a,b}" * 40).to_s)
  end

  def test_braces_that_stand_for_1000_alternatives_are_a_glob
    assert_equal(["999"], select("{0,1,2,3,4,5,6,7,8,9}" * 3, "999"))
  end

  private def select(glob, *paths)
    Alibi::Glob.new(glob).alternatives.select(paths)
  end

  private def refusal(text)
    error = assert_raises(Alibi::Error) { Alibi::Glob.new(text).alternatives }
    error.message
  end
end
