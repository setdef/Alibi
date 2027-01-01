# frozen_string_literal: true

require "fileutils"
require "memory_project"
require "recording_launch"
require "stringio"
require "test_helper"
require "tmpdir"
require "variables"

module Alibi
  module InitFixtures
    ABOUT = "Every TODO waits on someone.\nBan it, and fix the code instead."
    ABOVE = <<~KDL
      // Alibi wrote this file. Change it only with alibi init, add, amend, or remove: an edit by hand breaks its seal.
      format 1

      about #"""
          Every TODO waits on someone.
          Ban it, and fix the code instead.
          """#
      files "lib/**/*.rb"
      pattern #"TODO"#

    KDL
    WRITTEN = Seal.new(ABOVE).sealed
    FLAGS = ["--files", "lib/**/*.rb", "--pattern", "TODO"].freeze
    public_constant(:ABOUT, :ABOVE, :WRITTEN, :FLAGS)

    def setup
      @out = StringIO.new
      @err = StringIO.new
      @folder = Dir.mktmpdir("alibi-init-")
      @projects = MemoryProject.new(["lib/a.rb", "done\n"], ["lib/b.rb", "x # TODO\n"], ["test/a.rb", "# TODO\n"])
    end

    def teardown
      FileUtils.remove_entry(@folder)
    end

    private def written(name)
      File.binread(File.join(@folder, name))
    end

    private def run_with(*arguments, stdin: "", terminal: false, launch: RecordingLaunch.new)
      editor = Editor.new(env: Variables.new(visual: "vim"), launch:, tmpdir: Dir.tmpdir)
      asking = Asking.new(stdin: StringIO.new(stdin), editor:, terminal:, folder: @folder)
      CommandLine.new(out: @out, err: @err, folder: @folder, project: @projects, asking:).run(arguments)
    end

    private def init(name, about: ABOUT, **)
      run_with("init", name, *FLAGS, "--about-file", "-", stdin: about, **)
    end

    private def init_after_separator(name)
      run_with("init", *FLAGS, "--about-file", "-", "--", name, stdin: ABOUT)
    end
  end
end
