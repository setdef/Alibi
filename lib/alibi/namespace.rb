# frozen_string_literal: true

module Alibi
  def self.const_added(name)
    super
    private_constant(name) unless %i[Program VERSION].include?(name)
  end
  private_class_method(:const_added)
end
