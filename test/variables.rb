# frozen_string_literal: true

# Stands in for ENV: answers the value of an environment variable from the variables it was given, written as
# keywords, such as `Variables.new(visual: "vim")` for VISUAL.
class Variables
  def initialize(**values)
    @values = values
  end

  def [](name)
    @values[name.downcase.to_sym]
  end
end
