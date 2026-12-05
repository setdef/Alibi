# frozen_string_literal: true

module Alibi
  class WalkStep
    def initialize(match, left, adding, out:)
      @match = match
      @left = left
      @adding = adding
      @out = out
      freeze
    end

    def take(walk)
      show
      walk.adding { |excusing| add(excusing) }
    rescue StoppedAtQuestion
      say(declined)
      walk.leaving
    end

    private def add(excusing)
      addition = @adding.addition(excusing)
      following = excusing.write(addition)
      say("added #{addition.said}")
      following
    end

    private def show
      say(@match)
      say("#{Count.new(@left, 'match', 'matches')} left; this one starts at #{@match.address}")
    end

    private def declined
      "nothing was written for #{@match.address}: an answer had nothing in it, so the match is left for a fix of the " \
        "code"
    end

    private def say(text)
      @out.puts(Escaped.new(text.to_s))
    end
  end
end
