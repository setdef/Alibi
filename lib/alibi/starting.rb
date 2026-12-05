# frozen_string_literal: true

module Alibi
  class Starting
    def initialize(request, surroundings)
      @request = request
      name = request.option("example")
      @example = surroundings.example(name) if name
      freeze
    end

    def glob
      Glob.new(@request.option("files") || @example&.glob || "")
    end

    def pattern
      Pattern.new(@example&.pattern || @request.option("pattern") || "")
    end

    def about
      @example&.about
    end
  end
end
