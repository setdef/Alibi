# frozen_string_literal: true

require "shellwords"

module Alibi
  class EditorCommand
    NONE = ["neither VISUAL nor EDITOR is set", "set one to an editor"].freeze
    private_constant(:NONE)

    def initialize(env:, question:)
      @question = question
      words = split(named_in(env))
      @program = words.first.to_s
      @arguments = words.drop(1)
      freeze
    end

    def run(launch, path)
      status = launch.run(@program, [*@arguments, path])
      raise(stopped_by(status)) if status.nonzero?
    rescue SystemCallError => e
      raise(cant_start(e))
    end

    private def named_in(env)
      values = [env["VISUAL"], env["EDITOR"]].map { |value| value.to_s.strip }
      values.find { |value| !value.empty? } || raise(@question.missing(*NONE))
    end

    private def stopped_by(status)
      EditorStopped.new(@program, status)
    end

    private def cant_start(error)
      cause = "the editor `#{@program}` can't start (#{SystemReason.new(error)})"
      @question.missing(cause, "set VISUAL or EDITOR to one that starts")
    end

    private def split(command)
      # Without a shell, which would run a second command in the value, so `~` and `$NAME` aren't expanded.
      Shellwords.split(command)
    rescue ArgumentError
      raise(@question.missing("the editor command `#{command}` has an unmatched quote", "fix it"))
    end
  end
end
