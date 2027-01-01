# frozen_string_literal: true

# Steep loads every target's signatures into every other. A target without a
# library that any of them names checks none of its files, and reports no error.
libraries = %w[
  digest ferro-kdl ferro-usage_lib fileutils find json minitest open3 securerandom shellwords stringio tmpdir
].freeze

target :lib do
  signature "sig"
  check "lib"
  check "exe/alibi"

  configure_code_diagnostics(Steep::Diagnostic::Ruby.all_error)

  library(*libraries)
end

target :tasks do
  signature "tasks/sig"
  check "tasks"

  configure_code_diagnostics(Steep::Diagnostic::Ruby.all_error)

  library(*libraries)
  library "ripper"
end
