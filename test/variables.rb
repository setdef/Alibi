# frozen_string_literal: true

class Variables
  def initialize(**values)
    @values = values
  end

  def [](name)
    @values[name.downcase.to_sym]
  end
end
