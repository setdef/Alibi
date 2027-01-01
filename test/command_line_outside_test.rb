# frozen_string_literal: true

require "add_fixtures"

# An alibi file outside the folder where Alibi runs, which each command that checks it against the project refuses.
class CommandLineOutsideTest < Minitest::Test
  include AddFixtures

  OUTSIDE = "is outside the folder where Alibi runs, which is where every glob starts: keep the alibi file in the " \
    "project, or, if this folder is below the top of the project, run Alibi at the top\n"
  private_constant(:OUTSIDE)

  def setup
    super
    write("todo.kdl", Alibi::Formats.one.write(alibi_file(alibi(SNIPPET))))
    FileUtils.mkdir_p(File.join(@folder, "lib"))
  end

  def test_a_check_refuses_it_and_checks_the_others
    write("lib/inside.kdl", written)

    assert_equal(2, in_lib("../todo.kdl", "inside.kdl"))
    assert_equal("alibi: ../todo.kdl: #{OUTSIDE}", @err.string)
    assert_match(/\Ainside\.kdl: failed: /, @out.string)
  end

  def test_each_command_that_reads_the_project_refuses_it_and_writes_nothing
    before = written

    [
      %w[add ../todo.kdl lib/a.rb:1],
      %w[add ../todo.kdl],
      %w[remove ../todo.kdl --stale],
      %w[init ../todo.kdl --files=* --pattern=TODO --about-file -],
    ].each { |arguments| assert_equal(2, in_lib(*arguments), arguments) }

    assert_equal("alibi: ../todo.kdl: #{OUTSIDE}" * 4, @err.string)
    assert_equal(before, written)
  end

  def test_list_amend_and_remove_by_id_take_it_from_anywhere
    id = AlibiIds.id(SNIPPET)
    write("lib/new.txt", "Another reason.\n")
    statuses = [
      in_lib("list", "../todo.kdl"),
      in_lib("amend", "../todo.kdl", id, "--reason-file", "new.txt"),
      in_lib("remove", "../todo.kdl", id),
    ]

    assert_equal([0, 0, 0], statuses)
    assert_empty(@err.string)
  end

  private def in_lib(*arguments)
    folder = File.join(@folder, "lib")
    asking = Alibi::Asking.new(stdin: StringIO.new("About."), terminal: false, folder:)
    Alibi::CommandLine.new(out: @out, err: @err, folder:, project: @projects, asking:).run(arguments)
  end
end
