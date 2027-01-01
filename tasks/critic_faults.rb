# frozen_string_literal: true

require "json"

# The faults that the gate refuses and RubyCritic has no option to fail on, such as one file's rating.
class CriticFaults
  RATING = "A"
  LOCATIONS_SHOWN = 3
  private_constant(:LOCATIONS_SHOWN, :RATING)

  # One line for each fault. Empty when there is none.
  def self.in_report(json, floor:)
    report = JSON.parse(json, symbolize_names: true)
    score = report[:score]
    lines = report[:analysed_modules].flat_map { |mod| in_module(mod) }
    lines.unshift("the score is #{score}, under #{floor}.") if score < floor
    lines
  end

  # The faults of one file.
  def self.in_module(mod)
    path = mod[:path]
    rating = mod[:rating]
    lines = mod[:smells].map { |smell| smell_line(smell) }
    (rating == RATING) ? lines : ["#{path} is rated #{rating}.", *lines]
  end
  private_class_method(:in_module)

  # The line for one smell.
  def self.smell_line(smell)
    places = smell[:locations].map { |location| "#{location[:path]}:#{location[:line]}" }
    more = places.size - LOCATIONS_SHOWN
    where = more.positive? ? "#{places.first(LOCATIONS_SHOWN).join(', ')} and #{more} more" : places.join(", ")
    "#{where}: #{smell[:context]} #{smell[:message]} (#{smell[:type]})"
  end
  private_class_method(:smell_line)
end
