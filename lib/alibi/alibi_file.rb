# frozen_string_literal: true

module Alibi
  class AlibiFile
    def self.parse(source, name: "FILE.kdl")
      Parser.new(source, name).alibi_file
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

    def listed_among(ids)
      @alibis.listed_among(ids)
    end

    def ids_starting(digits)
      @alibis.ids_starting(digits)
    end

    def check(project, name: nil)
      files = covered_in(project).to_h { |path| [path, project.file(path)] }
      excuses = Excuses.new(Advice.new(name))
      @alibis.verdict(files, files.transform_values { |file| @pattern.matches(file) }, excuses)
    end

    def matches_in(file)
      @pattern.matches(file)
    end

    def files_in(project)
      @glob.files_in(project)
    end

    private def covered_in(project)
      files_in(project)
    rescue Glob::Fault => e
      raise(e.in_alibi_file)
    end
  end
end
