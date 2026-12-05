# frozen_string_literal: true

require "add_fixtures"

# What the tests of `alibi add FILE`, with no match address, need beyond AddFixtures: the three matches of the code that
# AddFixtures gives (the one on line 1, and the two that share line 5), the four answers that each match gets from the
# editor, and the alibi that each answer makes.
module AddWalkFixtures
  include AddFixtures

  TAX = "def tax # TODO # TODO"
  # The snippet and the occurrence of the alibi for each match, by its number in the order of the check.
  ALIBIS = { 1 => [AddFixtures::SNIPPET, nil], 2 => [TAX, 1], 3 => [TAX, 2] }.freeze
  FINISH = "to check it, run alibi todo.kdl\n"
  public_constant(:TAX, :ALIBIS, :FINISH)

  # Stands in for an editor that writes each text it is given, one for each question, and ends with a failure when it
  # has none left.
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

  # The four answers that the match with this number gets.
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

  # An editor that writes the next text for each question, and leaves the template as it is, which is an empty answer,
  # when it has none left.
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
    Alibi::Formats.one.write(alibi_file(*alibis_for(*numbers)))
  end
end
