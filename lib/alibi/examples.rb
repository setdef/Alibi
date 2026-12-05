# frozen_string_literal: true

module Alibi
  class Examples
    PATH = File.expand_path("../../examples/alibi", File.dirname(__FILE__))
    private_constant(:PATH)

    def initialize(folder = PATH)
      @folder = folder
      freeze
    end

    def names
      Dir.glob("*.kdl", base: @folder, sort: true).map { |file| File.basename(file, ".kdl") }
    end

    def matching(glob, pattern)
      names.select { |name| named(name).has?(glob, pattern) }
    end

    def named(name)
      return Example.new(name, File.binread(File.join(@folder, "#{name}.kdl"))) if names.include?(name)

      raise(Error, "no example is named #{name}: the examples are #{Series.new(names)}")
    end
  end
end
