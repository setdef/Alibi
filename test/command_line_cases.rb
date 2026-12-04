# frozen_string_literal: true

# The command lines to compare, made from the spec, so that a change to the spec adds cases by itself.
class CommandLineCases
  def initialize(spec)
    @spec = spec
  end

  # Every command line, as the words after `alibi`.
  def all
    ([[]] + each_switch + switches_together + files + separated + commands + unknown + abbreviated + @spec.examples)
      .uniq
  end

  # Each flag alone, then beside an alibi file on either side of it.
  private def each_switch
    @spec.switches.flat_map { |switch| [[switch], [switch, "a.kdl"], ["a.kdl", switch]] }
  end

  private def switches_together
    [@spec.switches, @spec.switches.reverse]
  end

  private def files
    [["a.kdl"], ["a.kdl", "b.kdl"], ["./unsafe"], ["dir/a.kdl", "b.kdl"]]
  end

  # Each word after a `--` is an alibi file, whatever it looks like.
  private def separated
    [["--"], ["--", "unsafe"], ["a.kdl", "--", "unsafe"], ["--", "--version"], ["a.kdl", "--", "--help", "-x"]] +
      @spec.switches.map { |switch| ["--", switch] }
  end

  # `list` is a command only as the first word, and takes alibi files and a `--` as the check does, but no flag.
  private def commands
    [["list"], ["list", "a.kdl", "b.kdl"], ["list", "./unsafe"], ["list", "--", "unsafe", "--version"]] +
      @spec.switches.flat_map { |switch| [["list", switch], ["list", "a.kdl", switch]] }
  end

  private def unknown
    [["--nope"], ["-x"], ["-h"], ["-V"], ["-x", "a.kdl"], ["a.kdl", "--nope"]]
  end

  # usage matches a flag's whole name, and so does Alibi.
  private def abbreviated
    long = @spec.switches.select { |switch| switch.start_with?("--") }
    long.flat_map do |switch|
      [[switch[0...-1]], [switch[0, 3]]]
    end
  end
end
