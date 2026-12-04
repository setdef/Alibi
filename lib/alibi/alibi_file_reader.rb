# frozen_string_literal: true

module Alibi
  class AlibiFileReader
    def initialize(path)
      @path = path
      freeze
    end

    def alibi_file
      AlibiFile.parse(bytes)
    end

    def bytes
      File.binread(@path)
    rescue SystemCallError => e
      raise(Error, "can't read the alibi file: #{SystemReason.new(e)}")
    end
  end
end
