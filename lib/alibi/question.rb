# frozen_string_literal: true

module Alibi
  class Question
    def initialize(name, text)
      @name = name
      @text = text
      freeze
    end

    def to_s
      @name
    end

    def flag
      "--#{@name}-file"
    end

    def template
      Template.new(@text)
    end

    def stopped
      Stopped.new("nothing was written, since `#{@name}` has no answer: fix the code instead")
    end

    def missing(cause, *remedies)
      instead = [*remedies, "pass #{flag} PATH, with - for standard input"].join(", or ")
      Error.new("`#{@name}` has no answer, since #{cause}: #{instead}")
    end
  end
end
