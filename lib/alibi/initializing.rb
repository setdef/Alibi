# frozen_string_literal: true

module Alibi
  class Initializing
    def initialize(request, locating:, asking:, out:)
      @request = request
      @locating = locating
      @asking = asking
      @out = out
      freeze
    end

    def run
      name = @request.alibi_file
      write(name)
      @out.puts(Escaped.new("wrote #{name}; to check it, run alibi #{FileWord.new(name)}"))
      ExitStatus::PASSED
    end

    private def write(name)
      file = @locating.new_file(name)
      # Everything that a check would refuse, and a file that exists, comes before the first question, so that no one
      # answers for an alibi file that can't be written.
      file.refuse_taken
      file.write(Formats.one.write(alibi_file))
    end

    private def alibi_file
      starting = Starting.new(@request, Examples.new)
      glob = starting.glob
      pattern = starting.pattern
      AlibiFile.new(glob:, pattern:).files_in(@locating, remedy: "or check the glob for a typo")
      AlibiFile.new(glob:, pattern:, about: starting.about || ask)
    end

    private def ask
      question = Question.new(
        "about",
        "What does this alibi file ban, and why does the project ban it?\n" \
          "Write it for a reader who wasn't there when the alibi file was created.",
        instead: "run alibi init again, and say what the alibi file bans and why"
      )
      path = @request.option("about-file")
      files = path ? { question => path } : {} #: Hash[Question, String]
      @asking.answers(files, input: @request.input?).ask(question)
    end
  end
end
