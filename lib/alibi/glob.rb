# frozen_string_literal: true

module Alibi
  class Glob
    FLAGS = File::FNM_PATHNAME | File::FNM_EXTGLOB | File::FNM_DOTMATCH
    private_constant(:FLAGS)

    def initialize(text)
      @text = text
      freeze
      reason = ProjectPath.new(text).refusal || Braces.new(text).refusal
      raise(Error, "the glob #{text.inspect} #{reason}") if reason
    end

    def select(paths)
      paths.select { |path| File.fnmatch?(@text, path, FLAGS) }
    end

    def to_s
      @text
    end
  end
end
