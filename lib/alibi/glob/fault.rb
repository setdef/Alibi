# frozen_string_literal: true

module Alibi
  class Glob
    class Fault < Error
      ELSEWHERE = ", in a new alibi file from alibi init, since no command changes a glob"
      private_constant(:ELSEWHERE)

      def initialize(fact, remedy:, written: "#{remedy}#{ELSEWHERE}")
        super("#{fact}: #{remedy}")
        @written = "#{fact}: #{written}"
      end

      def in_alibi_file
        # Advice to change the glob would send its reader to edit a sealed file by hand.
        Error.new(@written)
      end
    end
  end
end
