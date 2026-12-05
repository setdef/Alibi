# frozen_string_literal: true

module Alibi
  class Asking
    def initialize(
      stdin: $stdin,
      editor: Editor.new(env: ENV, launch: Launch.new, tmpdir: Dir.tmpdir),
      terminal: stdin.tty?
    )
      @stdin = stdin
      @editor = editor
      @terminal = terminal
      freeze
    end

    def answers(files, folder:, input:)
      otherwise = Interactive.new(terminal: @terminal, input:, editor: @editor)
      Answers.new(files:, stdin: @stdin, folder:, otherwise:)
    end
  end
end
