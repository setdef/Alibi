# frozen_string_literal: true

module Alibi
  class Excusing
    def initialize(alibi_file, project, name)
      @alibi_file = alibi_file
      @project = project
      @name = name
      @before = alibi_file.check(project, name:)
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
      SnippetChoice.new(file, match, @alibi_file.matches_in(file))
    end

    def added(alibi, match)
      added = @alibi_file.adding(alibi)
      Addition.new(@before, added.check(@project, name: @name)).check(match)
      added
    end
  end
end
