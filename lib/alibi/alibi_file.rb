# frozen_string_literal: true

module Alibi
  class AlibiFile
    def self.parse(source)
      Parser.new(source).alibi_file
    end

    def initialize(glob:, pattern:, alibis: [], about: nil)
      @glob = glob
      @pattern = pattern
      @alibis = Alibis.new(alibis)
      @about = about
      freeze
      problem = BlankAnswers.new({ about: }.compact).refusal
      raise(Error, "the alibi file #{problem}") if problem
    end

    def values
      NodeValues.new({ about: @about, files: @glob.to_s, pattern: @pattern.source })
    end

    def alibi_values
      @alibis.values
    end

    def values_of(alibi)
      @alibis.values_of(alibi)
    end

    def listed
      @alibis.listed
    end

    def adding(alibi)
      AlibiFile.new(glob: @glob, pattern: @pattern, alibis: @alibis.adding(alibi), about: @about)
    end

    def amending(id, answers)
      AlibiFile.new(glob: @glob, pattern: @pattern, alibis: @alibis.amending(id, answers), about: @about)
    end

    def removing(ids)
      AlibiFile.new(glob: @glob, pattern: @pattern, alibis: @alibis.removing(ids), about: @about)
    end

    def name_of(alibi)
      @alibis.name_of(alibi)
    end

    def by_hand?
      !@about
    end

    def listed_among(ids)
      @alibis.listed_among(ids)
    end

    def ids_starting(digits)
      @alibis.ids_starting(digits)
    end

    def check(project, name: nil)
      files = files_in(project).to_h { |path| [path, project.file(path)] }
      excuses = Excuses.new(Advice.new(self, name))
      @alibis.verdict(files, files.transform_values { |file| @pattern.matches(file) }, excuses)
    end

    def matches_in(file)
      @pattern.matches(file)
    end

    def files_in(project)
      paths = @glob.select(project.paths)
      return paths unless paths.empty?

      # An alibi file that checks nothing most likely has a mistyped glob.
      raise(
        Error,
        "the glob #{@glob.to_s.inspect} matches no file in the project: check it for a typo, or delete the alibi file"
      )
    end
  end
end
