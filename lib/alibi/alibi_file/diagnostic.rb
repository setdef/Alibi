# frozen_string_literal: true

module Alibi
  class AlibiFile
    class Diagnostic
      def initialize(error)
        @message = error.message
        @fault, = error.diagnostics
        @lines = Lines.new(error.input)
        freeze
      end

      def to_s
        fault = @fault
        return @message unless fault

        "#{fault.message || @message} (#{place(fault.span.begin)})"
      end

      private def place(offset)
        "#{@lines.number(offset)}:#{@lines.column(offset)}"
      end
    end
  end
end
