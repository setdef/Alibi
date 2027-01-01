# frozen_string_literal: true

require "test_helper"

module Alibi
  class ShellWordTest < Minitest::Test
    PLAIN = ["-", "PATH", "lib/invoice.rb:2:5", "Makefile:3", "why.txt"].freeze
    private_constant(:PLAIN)

    def test_is_a_word_that_a_shell_reads_as_it_is_unchanged_on_every_system
      [false, true].each do |windows|
        PLAIN.each { |text| assert_equal(text, word(text, windows:)) }
      end
    end

    def test_is_the_word_as_a_posix_shell_reads_it
      assert_equal("answers/it\\'s\\ mine.txt", word("answers/it's mine.txt"))
      assert_equal("\\$HOME/a.txt", word("$HOME/a.txt"))
    end

    def test_is_the_word_in_double_quotes_on_windows_when_it_holds_more_than_a_bare_word_may
      assert_equal(%("answers\\it's mine.txt"), word("answers\\it's mine.txt", windows: true))
    end

    def test_is_an_empty_word_as_a_shell_reads_one
      assert_equal("''", word(""))
      assert_equal('""', word("", windows: true))
    end

    private def word(text, windows: false)
      ShellWord.new(text, windows:).to_s
    end
  end
end
