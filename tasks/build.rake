# frozen_string_literal: true

FLEDGE_ENV = {
  BUNDLE_GEMFILE: File.expand_path("../build/Gemfile", __dir__),
  BUNDLE_WITHOUT: "check",
}.transform_keys(&:to_s).freeze

desc "Build Alibi for this computer with Fledge, into build/dist"
task :build do
  # Without these gems in sight, Bundler can't switch to the version that locked build/Gemfile.lock, and rewrites the
  # lock.
  gem_path = (Gem.path + [Gem.default_dir]).uniq.join(File::PATH_SEPARATOR)
  env = FLEDGE_ENV.merge({ GEM_PATH: gem_path }.transform_keys(&:to_s))
  Bundler.with_unbundled_env do
    sh(env, "bundle", "install", chdir: "build")
    sh(env, "bundle", "exec", "fledge", "build", "..", chdir: "build")
  end
end
