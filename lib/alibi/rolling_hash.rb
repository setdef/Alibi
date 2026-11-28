# frozen_string_literal: true

module Alibi
  class RollingHash
    BASE = 1_000_003
    MODULUS = 2_147_483_647
    # A prime modulus under 2**31 and a base under 2**20 keep every product
    # under 2**62, so the arithmetic never leaves Ruby's fixed-size integers.
    private_constant(:BASE, :MODULUS)

    def initialize(numbers)
      prefixes = [0]
      powers = [1]
      numbers.each do |number|
        # Each number counts one more than itself, so a run that starts with 0
        # doesn't hash as the shorter run after it.
        prefixes << (((prefixes.last * BASE) + number + 1) % MODULUS)
        # The hash of a run takes its prefix times BASE raised to the run's length, so
        # each power is multiplied out once here, not raised afresh for each run.
        powers << ((powers.last * BASE) % MODULUS)
      end
      @prefixes = prefixes.freeze
      @powers = powers.freeze
      freeze
    end

    def of(start, size)
      (@prefixes[start + size] - (@prefixes[start] * @powers[size])) % MODULUS
    end
  end
end
