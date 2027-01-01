# frozen_string_literal: true

require "fileutils"
require "recording_launch"
require "test_helper"
require "tmpdir"
require "variables"

module Alibi
  class EditorTest < Minitest::Test
    QUESTION = Question.new("reason", "Why is the match necessary here?")
    private_constant(:QUESTION)

    def setup
      @tmpdir = Dir.mktmpdir("alibi-editor-")
    end

    def teardown
      FileUtils.remove_entry(@tmpdir)
    end

    def test_starts_the_editor_on_a_file_that_holds_the_template
      launch = RecordingLaunch.new
      editor(Variables.new(visual: "vim"), launch).answer(QUESTION)

      assert_equal([QUESTION.template.to_s], launch.seen)
      assert_equal("reason.txt", File.basename(launch.path))
    end

    def test_the_file_is_under_a_folder_of_its_own_in_the_temporary_folder_it_was_given
      launch = RecordingLaunch.new
      editor(Variables.new(visual: "vim"), launch).answer(QUESTION)

      assert_equal(@tmpdir, File.dirname(launch.path, 2))
    end

    def test_the_answer_is_what_the_editor_left_without_the_comment_lines
      launch = RecordingLaunch.new { |path| File.write(path, "Why:\r\n  because.\r\n#{File.read(path)}") }

      answer = editor(Variables.new(visual: "vim"), launch).answer(QUESTION)

      assert_equal("Why:\n  because.", answer.to_s)
    end

    def test_an_editor_that_leaves_the_template_alone_gives_an_empty_answer
      assert_predicate(editor(Variables.new(visual: "vim"), RecordingLaunch.new).answer(QUESTION), :empty?)
    end

    def test_visual_comes_before_editor
      launch = RecordingLaunch.new
      editor(Variables.new(visual: "nano", editor: "vim"), launch).answer(QUESTION)

      assert_equal("nano", launch.program)
    end

    def test_editor_is_used_when_visual_is_missing
      launch = RecordingLaunch.new
      editor(Variables.new(editor: "vim"), launch).answer(QUESTION)

      assert_equal("vim", launch.program)
    end

    def test_editor_is_used_when_visual_is_blank
      launch = RecordingLaunch.new
      editor(Variables.new(visual: "  ", editor: "vim"), launch).answer(QUESTION)

      assert_equal("vim", launch.program)
    end

    def test_removes_the_file_after_an_answer
      editor(Variables.new(visual: "vim"), RecordingLaunch.new).answer(QUESTION)

      assert_empty(Dir.children(@tmpdir))
    end

    def test_removes_the_file_when_someone_interrupts_with_ctrl_c
      launch = RecordingLaunch.new { |_path| raise(Interrupt) }

      assert_raises(Interrupt) { editor(Variables.new(visual: "vim"), launch).answer(QUESTION) }
      assert_empty(Dir.children(@tmpdir))
    end

    private def editor(env, launch)
      Editor.new(env:, launch:, tmpdir: @tmpdir)
    end
  end
end
