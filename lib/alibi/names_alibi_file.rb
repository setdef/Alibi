# frozen_string_literal: true

module Alibi
  module NamesAlibiFile
    def alibi_file
      @parsed.alibi_files.first.to_s
    end
  end
end
