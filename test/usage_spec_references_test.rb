# frozen_string_literal: true

require "test_helper"

# The comments of the usage spec say which file holds what, and a rename of a file leaves such a comment pointing at
# nothing.
class UsageSpecReferencesTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  FILE = %r{\b(?:lib|test|docs)/[\w./-]*\w\.(?:rb|md)\b}
  private_constant(:ROOT, :FILE)

  def test_every_file_of_the_project_that_the_spec_names_exists
    # The comments, and not the help, which names files of a project that uses Alibi, such as lib/invoice.rb.
    comments = File.read(File.join(ROOT, "alibi.usage.kdl")).lines.grep(%r{\A\s*//})
    named = comments.join.scan(FILE).uniq

    assert_includes(named, "lib/alibi/request.rb")
    assert_empty(named.reject { |path| File.file?(File.join(ROOT, path)) })
  end
end
