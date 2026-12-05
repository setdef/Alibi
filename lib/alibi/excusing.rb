# frozen_string_literal: true

module Alibi
  class Excusing
    def initialize(file, project, name, before: file.alibi_file.check(project, name:))
      @file = file
      @project = project
      @name = name
      @before = before
      freeze
    end

    def unexcused
      UnexcusedMatches.new(@before.unexcused_matches)
    end

    def match(address)
      PickedMatch.new(address, @name).in(@before)
    end

    def choice(address, match)
      file = address.file_in(@project)
      SnippetChoice.new(file, match, @file.alibi_file.matches_in(file))
    end

    def added(alibi, match)
      added = @file.alibi_file.adding(alibi)
      after = added.check(@project, name: @name)
      Addition.new(@before, after).check(match)
      # The check with the new alibi is the check that finds the matches that have no alibi after it.
      Excusing.new(@file.write(Formats.one.write(added)), @project, @name, before: after)
    end

    def name_of(alibi)
      @file.alibi_file.name_of(alibi)
    end
  end
end
