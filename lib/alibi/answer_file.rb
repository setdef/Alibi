# frozen_string_literal: true

module Alibi
  class AnswerFile
    def initialize(path, template)
      @path = path
      @template = template
      freeze
    end

    def edit
      File.binwrite(@path, @template.to_s)
      yield(@path)
      @template.answer(File.binread(@path))
    end
  end
end
