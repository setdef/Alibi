# frozen_string_literal: true

require "tmpdir"

module Alibi
  class Editor
    def initialize(env:, launch:, tmpdir:)
      @env = env
      @launch = launch
      @tmpdir = tmpdir
      freeze
    end

    def answer(question)
      command = EditorCommand.new(env: @env, question:)
      Dir.mktmpdir("alibi-", @tmpdir) { |folder| edit(command, question, folder) }
    end

    private def edit(command, question, folder)
      AnswerFile.new(File.join(folder, "#{question}.txt"), question.template).edit do |path|
        command.run(@launch, path)
      end
    end
  end
end
