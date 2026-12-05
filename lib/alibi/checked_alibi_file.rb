# frozen_string_literal: true

module Alibi
  class CheckedAlibiFile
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

    def addition(address)
      match = match(address)
      Addition.new(@file.alibi_file, choice(address, match).alibi(yield(match)), match, @name)
    end

    def write(addition)
      added = addition.alibi_file
      after = added.check(@project, name: @name)
      addition.check(@before, after)
      # The check with the new alibi is the check that finds the matches that have no alibi after it.
      CheckedAlibiFile.new(@file.write(Formats.one.write(added)), @project, @name, before: after)
    end

    private def choice(address, match)
      file = address.file_in(@project)
      SnippetChoice.new(file, match, @file.alibi_file.matches_in(file))
    end
  end
end
