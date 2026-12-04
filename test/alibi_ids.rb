# frozen_string_literal: true

require "digest"

# The ID of an alibi, worked out from the rule the glossary gives and not by Alibi's code, and the words a message calls
# an alibi by.
module AlibiIds
  extend self

  # The SHA-256 digest of the alibi's path, a NUL byte, the lines of its snippet without their indent joined with LF, a
  # NUL byte, and its occurrence, as lowercase hexadecimal.
  def digest(snippet, path: "lib/a.rb", occurrence: nil)
    lines = snippet.lines.map { it.chomp.lstrip }
    Digest::SHA256.hexdigest("#{path}\0#{lines.join("\n")}\0#{occurrence}")
  end

  # The first +length+ digits of the digest.
  def id(snippet, path: "lib/a.rb", occurrence: nil, length: 7)
    digest(snippet, path:, occurrence:)[0, length]
  end

  # How a message calls the alibi: `the alibi 3f2a9c1 for "x # TODO"`.
  def called(snippet, path: "lib/a.rb", occurrence: nil, length: 7)
    first = snippet.lines.first.chomp.lstrip
    %(the alibi #{id(snippet, path:, occurrence:, length:)} for "#{first}")
  end
end
