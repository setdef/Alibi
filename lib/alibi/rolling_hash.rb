# frozen_string_literal: true

module Alibi
  class RollingHash
    BASE = 1_000_003
    MODULUS = 2_147_483_647
    # These keep every product under 2**62, where Ruby's integers stop being fixed-size.
    private_constant(:BASE, :MODULUS)

    def initialize(numbers)
      prefixes = [0]
      powers = [1]
      numbers.each do |number|
        # Without the + 1, a run that starts with 0 would hash like the same run without it.
        prefixes << (((prefixes.last * BASE) + number + 1) % MODULUS)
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
