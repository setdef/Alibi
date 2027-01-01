# frozen_string_literal: true

require "rubocop"

# RuboCop takes the topmost folder with a Gemfile as the root (rubocop/rubocop#11011), and has no setting for it.
RuboCop::ConfigFinder.project_root = File.expand_path("..", File.dirname(__FILE__))
