# frozen_string_literal: true

require "test_helper"
require "tmpdir"

module Alibi
  class SystemReasonTest < Minitest::Test
    def test_leaves_out_the_call_that_ruby_adds_to_what_the_system_says
      Dir.mktmpdir("alibi-system-reason-") do |folder|
        error = assert_raises(SystemCallError) { File.binread(File.join(folder, "missing.txt")) }

        assert_equal("no such file or directory", SystemReason.new(error).to_s)
      end
    end

    def test_leaves_out_the_path_that_ruby_adds_when_it_cannot_start_a_program
      error = assert_raises(SystemCallError) { Process.spawn(%w[alibi-no-such-program x]) }

      assert_match(/alibi-no-such-program/, error.message)
      assert_equal("no such file or directory", SystemReason.new(error).to_s)
    end

    def test_lowercases_what_the_system_says_when_ruby_adds_nothing
      assert_equal("permission denied", SystemReason.new(Errno::EACCES.new).to_s)
    end
  end
end
