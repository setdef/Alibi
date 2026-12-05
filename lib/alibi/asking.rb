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
      otherwise = Interactive.new(terminal: @terminal, input:, editor: @editor)
      Answers.new(files:, stdin: @stdin, folder: @folder, otherwise:)
    end
  end
end
