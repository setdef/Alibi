# frozen_string_literal: true

require "memory_project"

module Alibi
  module AlibiCheck
    CODE = <<~RUBY
      def a
        x # TODO
      end

      def b
        x # TODO
        y # TODO # TODO
      end
    RUBY
    STALE = "matches nothing: remove it, or bring its path and snippet up to date"
    public_constant(:CODE, :STALE)

    def alibi(snippet, path: "lib/a.rb", occurrence: nil, reason: nil)
      @reasons = (@reasons || 0) + 1
      reason ||= "Why #{@reasons}."
      AlibiFile::Alibi.new(path:, snippet: Snippet.new(snippet), answers: { reason: }, occurrence:)
    end

    def code_alibis
      [
        alibi("x # TODO\nend"),
        alibi("def b\nx # TODO"),
        alibi("y # TODO # TODO", occurrence: 1),
        alibi("y # TODO # TODO", occurrence: 2),
      ]
    end

    def check(*alibis, file: CODE, name: nil)
      glob = Glob.new("lib/**/*.rb")
      alibi_file = AlibiFile.new(glob:, pattern: Pattern.new("TODO"), alibis:)
      alibi_file.check(MemoryProject.new(["lib/a.rb", file], ["test/a.rb", "x # TODO\n"]), name:)
    end
  end
end
