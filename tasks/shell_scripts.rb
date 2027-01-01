# frozen_string_literal: true

# Finds shell scripts, by extension or shebang line.
class ShellScripts
  SHEBANG = %r{\A#!\s*(?:/usr/bin/env\s+(?:-S\s+)?|/\S*/)(?:sh|bash|dash|ksh)(?:\s|\z)}
  private_constant(:SHEBANG)

  # The scripts among +paths+, in order.
  def self.among(paths)
    paths.select { |path| File.file?(path) && script?(path) }
  end

  # Whether the file at +path+ is a script. A binary file is none.
  def self.script?(path)
    File.extname(path) == ".sh" || File.open(path, "rb", &:gets).to_s.match?(SHEBANG)
  end
end
