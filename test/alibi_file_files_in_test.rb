# frozen_string_literal: true

require "memory_project"
require "sealed_text"
require "test_helper"

module Alibi
  class AlibiFileFilesInTest < Minitest::Test
    include(SealedText)

    TODOS = <<~KDL
      files "lib/**/*.rb"
      pattern "TODO"
    KDL
    private_constant(:TODOS)

    def test_are_the_paths_the_glob_matches_with_no_file_read_and_no_pattern_run
      project = MemoryProject.new(["lib/a.rb", "# TODO\n"], ["logo.png", "\xFF".b], ["lib/b.rb", "\xFF".b])

      assert_equal(["lib/a.rb", "lib/b.rb"], AlibiFile.parse(sealed(TODOS)).files_in(project))
    end

    def test_are_none_when_the_glob_matches_no_path_and_that_is_an_error_as_a_check_has_it
      error = assert_raises(Error) { AlibiFile.parse(sealed(TODOS)).files_in(MemoryProject.new(["a.txt", ""])) }

      assert_includes(error.message, 'the glob "lib/**/*.rb" matches no file under the folder where Alibi runs')
    end
  end
end
