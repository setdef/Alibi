# frozen_string_literal: true

require "add_fixtures"

module Alibi
  module AddWalkFixtures
    include AddFixtures

    TAX = "def tax # TODO # TODO"
    ALIBIS = { 1 => [AddFixtures::SNIPPET, nil], 2 => [TAX, 1], 3 => [TAX, 2] }.freeze
    FINISH = "to check it, run alibi todo.kdl\n"
    public_constant(:TAX, :ALIBIS, :FINISH)

    class EditorFailingAfter
      def initialize(texts)
        @texts = texts.dup
      end

      def run(_program, arguments)
        text = @texts.shift
        return 1 unless text

        File.write(arguments.last, "#{text}\n")
        0
      end
    end

    private def texts(number)
      ANSWERS.values.map { |text| "#{text} #{number}" }
    end

    private def alibis_for(*numbers)
      numbers.map do |number|
        snippet, occurrence = ALIBIS[number]
        alibi(snippet, answers: ANSWERS.keys.zip(texts(number)).to_h, occurrence:)
      end
    end

    private def id(number)
      snippet, occurrence = ALIBIS[number]
      AlibiIds.id(snippet, occurrence:)
    end

    private def editor_writing(*texts)
      RecordingLaunch.new { |path| File.write(path, "#{texts.shift}\n") }
    end

    private def edited(launch)
      launch.started.map { |words| File.basename(words.last, ".txt") }
    end

    private def walk(*, launch: RecordingLaunch.new, **)
      run_with("add", "todo.kdl", *, terminal: true, launch:, **)
    end

    private def written_for(*numbers)
      Formats.one.write(alibi_file(*alibis_for(*numbers)))
    end
  end
end
