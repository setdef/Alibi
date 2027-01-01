# frozen_string_literal: true

require "digest"

module AlibiIds
  extend self

  # Repeats the rule instead of calling Alibi::Id, so that no test compares Alibi's code with itself.
  def digest(snippet, path: "lib/a.rb", occurrence: nil)
    lines = snippet.lines.map { it.chomp.lstrip }
    Digest::SHA256.hexdigest("#{path}\0#{lines.join("\n")}\0#{occurrence}")
  end

  def id(snippet, path: "lib/a.rb", occurrence: nil, length: 7)
    digest(snippet, path:, occurrence:)[0, length]
  end

  def called(snippet, path: "lib/a.rb", occurrence: nil, length: 7)
    first = snippet.lines.first.chomp.lstrip
    %(the alibi #{id(snippet, path:, occurrence:, length:)} for "#{first}")
  end
end
