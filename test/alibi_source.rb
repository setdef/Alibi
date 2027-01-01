# frozen_string_literal: true

require "sealed_text"

module Alibi
  module AlibiSource
    HEAD = <<~KDL
      files "lib/**/*.rb"
      pattern #"TODO\\b"#
    KDL
    OTHERS = <<~KDL.gsub(/^/, "  ")
      id "0000000"
      tried "Tried it."
      evidence "Evidence."
      unfixable "Unfixable."
    KDL
    public_constant(:HEAD, :OTHERS)

    def alibi(body)
      SealedText.nodes("#{HEAD}alibi \"a\" {\n#{OTHERS}  #{body}\n}\n")
    end

    def assert_error(message, source)
      error = assert_raises(Error) { AlibiFile.parse(source) }

      assert_equal(message, error.message)
    end
  end
end
