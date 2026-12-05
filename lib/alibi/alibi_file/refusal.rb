# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Refusal
      def initialize(path:, answers:, occurrence:)
        @path = path
        @answers = answers
        @occurrence = occurrence
        freeze
      end

      def message
        path = ProjectPath.new(@path).refusal
        return "has the path #{@path.inspect}, which #{path}" if path

        BlankAnswers.new(@answers).refusal || occurrence
      end

      private def occurrence
        "has occurrence #{@occurrence}: count the matches in its snippet from 1" if @occurrence&.<(1)
      end
    end
  end
end
