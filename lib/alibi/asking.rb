# frozen_string_literal: true

module Alibi
  class Asking
    def initialize(
      stdin: $stdin,
      editor: Editor.new(env: ENV, launch: Launch.new, tmpdir: Dir.tmpdir),
      terminal: stdin.tty?,
      folder: Dir.pwd
    )
      @stdin = stdin
      @editor = editor
      @terminal = terminal
      @folder = folder
      freeze
    end

    def in(folder)
      Asking.new(stdin: @stdin, editor: @editor, terminal: @terminal, folder:)
    end

    def answers(files, input:)
      Answers.new(files:, stdin: @stdin, folder: @folder, otherwise: interactive(input))
    end

    def unavailable(input:)
      interactive(input).unavailable
    end

    private def interactive(input)
      Interactive.new(terminal: @terminal, input:, editor: @editor)
    end
  end
end
