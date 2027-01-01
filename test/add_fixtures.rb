# frozen_string_literal: true

require "alibi_ids"
require "fileutils"
require "memory_project"
require "recording_launch"
require "stringio"
require "test_helper"
require "tmpdir"
require "variables"

module Alibi
  module AddFixtures
    CODE = "def total(lines) # TODO\n  lines.sum\nend\n\ndef tax # TODO # TODO\nend\n"
    ANSWERS = {
      tried: "Split total into two methods.",
      evidence: "Issue #12.",
      unfixable: "The worksheet fixes the order of the lines.",
      reason: "total follows the worksheet line by line.",
    }.freeze
    ABOUT = "Every TODO waits on someone."
    SNIPPET = "def total(lines) # TODO"
    public_constant(:CODE, :ANSWERS, :ABOUT, :SNIPPET)

    def setup
      @out = StringIO.new
      @err = StringIO.new
      @folder = Dir.mktmpdir("alibi-add-")
      @projects = MemoryProject.new(["lib/a.rb", CODE], ["test/a.rb", "# TODO\n"])
      write("todo.kdl", Formats.one.write(alibi_file))
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    private def alibi_file(*alibis)
      AlibiFile.new(glob: Glob.new("lib/**/*.rb"), pattern: Pattern.new("TODO"), alibis:, about: ABOUT)
    end

    private def alibi(snippet, answers: ANSWERS, occurrence: nil)
      AlibiFile::Alibi.new(path: "lib/a.rb", snippet: Snippet.new(snippet), answers:, occurrence:)
    end

    private def write(name, text)
      FileUtils.mkdir_p(File.dirname(File.join(@folder, name)))
      File.binwrite(File.join(@folder, name), text)
    end

    private def written(name = "todo.kdl")
      File.binread(File.join(@folder, name))
    end

    private def answer_flags(answers = ANSWERS)
      answers.flat_map do |question, text|
        write("#{question}.txt", "#{text}\n")
        ["--#{question}-file", "#{question}.txt"]
      end
    end

    private def run_with(*arguments, stdin: "", terminal: false, launch: RecordingLaunch.new, visual: "vim")
      editor = Editor.new(env: Variables.new(visual:), launch:, tmpdir: Dir.tmpdir)
      asking = Asking.new(stdin: StringIO.new(stdin), editor:, terminal:, folder: @folder)
      CommandLine.new(out: @out, err: @err, folder: @folder, project: @projects, asking:).run(arguments)
    end

    private def add(address = "lib/a.rb:1", answers = ANSWERS)
      run_with("add", "todo.kdl", address, *answer_flags(answers))
    end
  end
end
