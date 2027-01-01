# frozen_string_literal: true

require "add_fixtures"

# What each command says of the glob of an alibi file that a check refuses. Nobody can change that glob.
class CommandLineGlobFaultsTest < Minitest::Test
  include AddFixtures

  CROWDED = ("{a,b}" * 10).freeze
  CROWDED_LINE = "the glob #{CROWDED.inspect} has braces that stand for more than 1000 alternatives: write a glob " \
    "with fewer, in a new alibi file from alibi init, since no command changes a glob\n".freeze
  private_constant(:CROWDED, :CROWDED_LINE)

  def test_a_check_says_to_write_a_new_alibi_file
    write_with_glob(CROWDED)

    assert_equal(2, run_with("todo.kdl"))
    assert_equal("alibi: todo.kdl: #{CROWDED_LINE}", @err.string)
  end

  def test_a_check_gives_the_glob_to_write_in_a_new_alibi_file_for_a_double_star_that_matches_no_folders
    write_with_glob("lib/**")

    assert_equal(2, run_with("todo.kdl"))
    assert_equal(
      "alibi: todo.kdl: the glob \"lib/**\" leaves out the files in deeper folders, since `**` matches any number of " \
        "folders only as a whole name with a `/` after it: write \"lib/**/*\" in place of \"lib/**\", in a new " \
        "alibi file from alibi init, since no command changes a glob\n",
      @err.string
    )
  end

  def test_add_and_remove_stale_refuse_it_as_a_check_does
    write_with_glob(CROWDED)

    assert_equal([2, 2], [add, run_with("remove", "todo.kdl", "--stale")])
    assert_equal("alibi: #{CROWDED_LINE}" * 2, @err.string)
  end

  # They read no project, and a list is how someone reads the alibis to move to a new alibi file.
  def test_list_amend_and_remove_by_id_read_the_alibi_file_whatever_its_glob
    write_with_glob(CROWDED)
    id = AlibiIds.id(SNIPPET)
    write("new.txt", "Another reason.\n")

    statuses = [
      run_with("list", "todo.kdl"),
      run_with("amend", "todo.kdl", id, "--reason-file", "new.txt"),
      run_with("remove", "todo.kdl", id),
    ]

    assert_equal([0, 0, 0], statuses)
    assert_empty(@err.string)
  end

  private def write_with_glob(glob)
    alibi_file = Alibi::AlibiFile.new(
      glob: Alibi::Glob.new(glob), pattern: Alibi::Pattern.new("TODO"), alibis: [alibi(SNIPPET)], about: ABOUT
    )
    write("todo.kdl", Alibi::Formats.one.write(alibi_file))
  end
end
