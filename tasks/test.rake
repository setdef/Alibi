# frozen_string_literal: true

require "minitest/test_task"

# SimpleCov has to start before the code under test loads.
Minitest::TestTask.create(:test) do |task|
  task.test_prelude = %(require "test/test_helper")
  task.test_globs = ["test/**/*_test.rb"]
end
