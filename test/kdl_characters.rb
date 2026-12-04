# frozen_string_literal: true

# The characters that KDL 2 forbids or reads as line breaks, which the writer of alibi files escapes. A scan of every
# code point, written in a raw multi-line string in a document, found ferro-kdl 0.1.3 refuse each forbidden one but
# U+007F, which it reads as text, and read each line break as one.
module KdlCharacters
  REFUSED = [
    "\u0000".."\u0008",
    "\u000E".."\u001F",
    "\u007F".."\u007F",
    "\u200E".."\u200F",
    "\u202A".."\u202E",
    "\u2066".."\u2069",
    "\uFEFF".."\uFEFF",
  ].flat_map(&:to_a).freeze

  # The line breaks other than LF, which a multi-line string uses between its lines.
  LINE_BREAKS = ["\u000B", "\u000C", "\u000D", "\u0085", "\u2028", "\u2029"].freeze

  # The characters that the tokenizer reads as whitespace, so a line of only these reads as an empty line.
  WHITESPACE = [
    "\u0009",
    "\u0020",
    "\u00A0",
    "\u1680",
    "\u2000",
    "\u2001",
    "\u2002",
    "\u2003",
    "\u2004",
    "\u2005",
    "\u2006",
    "\u2007",
    "\u2008",
    "\u2009",
    "\u200A",
    "\u202F",
    "\u205F",
    "\u3000",
  ].freeze

  # The characters beside those ranges, which are text like any other.
  BESIDE = ["\u007E", "\u0080", "\u2027", "\u2030", "\u2065", "\u206A", "\uFEFE", "\uFF00"].freeze

  public_constant(:REFUSED, :LINE_BREAKS, :WHITESPACE, :BESIDE)
end
