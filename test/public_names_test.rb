# frozen_string_literal: true

require "test_helper"

class PublicNamesTest < Minitest::Test
  SIGNATURES = File.expand_path("../sig", __dir__)
  private_constant(:SIGNATURES)

  def test_code_outside_the_module_can_reach_only_the_version_and_the_program
    assert_equal([%i[Program VERSION], []], [Alibi.constants.sort, Alibi.singleton_methods])
  end

  def test_only_the_signatures_of_public_names_are_outside_the_internal_folder
    public_signatures = Dir.glob("**/*.rbs", base: SIGNATURES).reject { |path| path.start_with?("_internal/") }

    assert_equal(%w[alibi.rbs alibi/program.rbs alibi/version.rbs], public_signatures.sort)
  end
end
