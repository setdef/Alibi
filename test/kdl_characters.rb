# frozen_string_literal: true

module KdlCharacters
  # KDL 2 forbids each of these, though ferro-kdl 0.9.0 reads U+007F as text.
  REFUSED = [
    "\u0000".."\u0008",
    "\u000E".."\u001F",
    "\u007F".."\u007F",
    "\u200E".."\u200F",
    "\u202A".."\u202E",
    "\u2066".."\u2069",
    "\uFEFF".."\uFEFF",
  ].flat_map(&:to_a).freeze

  # All but LF, which a multi-line string has between its lines.
  LINE_BREAKS = ["\u000B", "\u000C", "\u000D", "\u0085", "\u2028", "\u2029"].freeze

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

  BESIDE = ["\u007E", "\u0080", "\u2027", "\u2030", "\u2065", "\u206A", "\uFEFE", "\uFF00"].freeze

  public_constant(:REFUSED, :LINE_BREAKS, :WHITESPACE, :BESIDE)
end
