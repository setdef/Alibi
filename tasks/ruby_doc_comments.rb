# frozen_string_literal: true

require "ripper"

# Finds the comments in Ruby files that RDoc would take as documentation, and count as coverage.
class RubyDocComments
  MODIFIER = /(?:(?:private|public|protected|module_function|private_class_method|public_class_method)\s+)?/
  DEFINITION = /\A\s*#{MODIFIER}(?:def|class|module|alias|attr_\w+)\b|\A\s*[A-Z]\w*\s*=(?![=~>])/
  DIRECTIVE = /\A#\s*(?:frozen_string_literal|encoding|coding|warn_indent|shareable_constant_value|rubocop|steep):/
  SKIPPED = %i[on_comment on_ignored_nl on_sp on_nl on_embdoc_beg on_embdoc on_embdoc_end].freeze
  private_constant(:DEFINITION, :DIRECTIVE, :MODIFIER, :SKIPPED)

  # One line for each fault in +source+, which came from +path+. Empty when there is none.
  def self.in_source(source, path)
    tokens = Ripper.lex(source)
    lines = source.lines
    code_lines = code_line_numbers(tokens)
    runs = comment_lines(tokens, lines).group_by { |line| code_lines.find { |number| number > line } }
    runs.filter_map { |next_line, run| message(path, run.min) if definition?(lines, next_line) }
  end

  # Counted from 1.
  def self.code_line_numbers(tokens)
    code = tokens.reject { |token| SKIPPED.include?(token[1]) }
    code.map { |token| token[0][0] }
  end
  private_class_method(:code_line_numbers)

  # Leaves out directives and comments that share a line with code.
  def self.comment_lines(tokens, lines)
    comments = tokens.select { |token| token[1] == :on_comment && !DIRECTIVE.match?(token[2]) }
    numbers = comments.map { |token| token[0][0] }
    numbers.select { |number| lines.at(number - 1).to_s.lstrip.start_with?("#") }
  end
  private_class_method(:comment_lines)

  # False for nil, which is past the last line of code.
  def self.definition?(lines, number)
    !number.nil? && DEFINITION.match?(lines.at(number - 1).to_s)
  end
  private_class_method(:definition?)

  # The line for one fault.
  def self.message(path, line)
    "#{path}:#{line}: A comment above a definition is RDoc documentation. Move it to the matching .rbs file, " \
      "or put it inside the body if it says why the code is written as it is."
  end
  private_class_method(:message)
end
