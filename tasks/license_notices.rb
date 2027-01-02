# frozen_string_literal: true

require "bundler"

# Finds the license notices that an unpacked archive or package lacks. Fledge puts each gem in an app
# as it was installed, and ferro-std's install goes on when it can't gather notices, so a build has
# to look in what it wrote.
class LicenseNotices
  # One Ferro gem as an app holds it.
  class FerroGem
    # Rust's standard library, which this gem alone carries, has notices of its own form.
    STD = "ferro-std"
    private_constant(:STD)

    # +folder+ is where the app has the gem.
    def initialize(name, folder)
      @name = name
      @folder = folder
    end

    # What is wrong with the gem's notices, or nil.
    def fault
      notices = find("LICENSE-DEPENDENCIES.md")
      return "no LICENSE-DEPENDENCIES.md" unless notices

      text = File.read(notices, encoding: "UTF-8")
      (@name == STD) ? std_fault(File.dirname(notices), text) : crates_fault(text)
    end

    private def crates_fault(text)
      return "LICENSE-DEPENDENCIES.md doesn't list its crates" unless text.match?(/links the \d+ crates? below/)

      "LICENSE-DEPENDENCIES.md lacks a license text" if text.include?("## License texts that no package has")
    end

    private def std_fault(licenses, text)
      library = File.join(licenses, "LICENSE-RUST-STANDARD-LIBRARY.html")
      return "no notices for Rust's standard library" unless text.include?("## Rust's standard library") &&
        File.file?(library)

      # On musl, the gem carries an unwinder too, under the name of GCC's.
      "no license of the unwinder" if unwinder? && !File.file?(File.join(licenses, "LICENSE-libunwind.txt"))
    end

    # At the gem's root in a precompiled gem, and beside the extension in one compiled from source.
    private def find(name)
      paths = Dir.glob("{,lib/ferro/*/licenses/}#{name}", base: @folder)
      File.join(@folder, paths.first) unless paths.empty?
    end

    private def unwinder?
      !Dir.glob("lib/ferro/*/libgcc_s.so.1", base: @folder).empty?
    end
  end
  private_constant(:FerroGem)

  # The Ferro gems that a lockfile's text locks, as a Hash of each name to its version.
  def self.locked(lockfile)
    specs = Bundler::LockfileParser.new(lockfile).specs
    ferro = specs.select { |spec| spec.name.start_with?("ferro-") }
    gems = ferro.to_h { |spec| [spec.name, spec.version.to_s] }
    raise(ArgumentError, "the lockfile has no Ferro gem") if gems.empty?

    gems
  end

  # +gems+ is each Ferro gem that the app has to hold, by name, with its version.
  def initialize(gems)
    @gems = gems
  end

  # What +folder+, an unpacked archive or package, lacks. Empty when it lacks nothing.
  def faults(folder)
    apps = Dir.glob("**/fledge.cfg", base: folder)
    return ["no one app in the folder, found #{apps.size}"] unless apps.one?

    app = File.join(folder, File.dirname(apps.first))
    file_faults(app) + gem_faults(app)
  end

  # What Fledge adds to an app has its notices in one file, and Alibi's license is with its code.
  private def file_faults(app)
    %w[app/LICENSE notices/NOTICES.txt].filter_map do |path|
      "the app has no #{path}" unless File.file?(File.join(app, path))
    end
  end

  private def gem_faults(app)
    @gems.filter_map do |name, version|
      # A Windows app has its Ruby in a folder of its own.
      folders = Dir.glob("{,ruby/}lib/ruby/gems/*/gems/#{name}-#{version}{,-*}", base: app)
      fault = folders.empty? ? "the app doesn't have it" : FerroGem.new(name, File.join(app, folders.first)).fault
      "#{name} #{version}: #{fault}" if fault
    end
  end
end
