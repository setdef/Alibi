# frozen_string_literal: true

module Alibi
  class Removing
    def initialize(request, locating:, out:)
      @request = request
      @locating = locating
      @out = out
      freeze
    end

    def run
      name = @request.alibi_file
      file = @locating.existing_file(name)
      removal = removal_in(file.alibi_file, name)
      file.write(Formats.one.write(removal.alibi_file))
      tell(removal)
    end

    private def removal_in(alibi_file, name)
      return stale_in(alibi_file, name) if @request.stale?

      selection = IdSelection.new(alibi_file, @request.ids)
      faults = selection.faults(name)
      # One ID that picks no alibi stops the command, since a person who wrote it didn't mean the others alone.
      raise(Faults.new(*faults)) unless faults.empty?

      Removal.new(alibi_file, selection.picked)
    end

    private def stale_in(alibi_file, name)
      # The check is what calls an alibi stale, so it runs against the project, which needs git, as a check does.
      stale = alibi_file.check(@locating.project_of(name), name:).stale
      raise(Error, none_stale) if stale.empty?

      Removal.new(alibi_file, stale, adjective: "stale")
    end

    private def none_stale
      name = @request.alibi_file
      "no alibi in #{name} is stale, so nothing was removed: " \
        "run alibi #{FileWord.new(name)} to see what the check finds"
    end

    private def tell(removal)
      name = @request.alibi_file
      @out.puts(Escaped.new("removed #{removal.said} from #{name}; to check it, run alibi #{FileWord.new(name)}"))
      ExitStatus::PASSED
    end
  end
end
