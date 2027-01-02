# frozen_string_literal: true

require_relative("test_helper")

# After test_helper, so that SimpleCov measures it.
require_relative("../tasks/license_notices")

require "fileutils"
require "tmpdir"

class LicenseNoticesTest < Minitest::Test
  KDL = [["ferro-kdl", "0.9.1"]].to_h.freeze
  STD_GEM = [["ferro-std", "0.1.6"]].to_h.freeze
  # What Fledge and Alibi put in every app, as each file's path and text.
  APP = [["fledge.cfg", ""], ["app/LICENSE", "MIT"], ["notices/NOTICES.txt", "notices"]].freeze
  CRATES = "This gem's compiled extension links the 22 crates below.\n"
  STD = "# Third-party notices\n\n## Rust's standard library\n\nLicense: Apache-2.0 OR MIT\n"
  private_constant(:KDL, :STD_GEM, :APP, :CRATES, :STD)

  def test_a_precompiled_gem_has_its_notices_at_its_root
    assert_empty(faults(kdl(["LICENSE-DEPENDENCIES.md", CRATES]) + APP))
  end

  def test_a_gem_compiled_from_source_has_them_beside_its_extension
    assert_empty(faults(kdl(["lib/ferro/kdl/licenses/LICENSE-DEPENDENCIES.md", CRATES]) + APP))
  end

  def test_the_app_may_be_anywhere_in_the_unpacked_folder
    files = kdl(["LICENSE-DEPENDENCIES.md", CRATES]) + APP

    assert_empty(faults(files.map { |path, text| ["package/app/#{path}", text] }))
  end

  def test_a_windows_app_has_its_gems_under_its_ruby
    files = kdl(["LICENSE-DEPENDENCIES.md", CRATES]).map { |path, text| ["ruby/#{path}", text] }

    assert_empty(faults(files + APP))
  end

  def test_a_gem_of_the_lockfile_that_the_app_lacks_is_a_fault
    assert_equal(["ferro-kdl 0.9.1: the app doesn't have it"], faults(APP))
  end

  def test_a_gem_with_no_notices_is_a_fault
    files = kdl(["README.rdoc", "ferro-kdl"]) + APP

    assert_equal(["ferro-kdl 0.9.1: no LICENSE-DEPENDENCIES.md"], faults(files))
  end

  def test_notices_that_the_install_could_not_gather_are_a_fault
    text = "This gem's compiled extension links crates whose licenses and notices\nthe install could not gather:\n"
    files = kdl(["LICENSE-DEPENDENCIES.md", text]) + APP

    assert_equal(["ferro-kdl 0.9.1: LICENSE-DEPENDENCIES.md doesn't list its crates"], faults(files))
  end

  def test_notices_that_lack_a_license_text_are_a_fault
    files = kdl(["LICENSE-DEPENDENCIES.md", "#{CRATES}\n## License texts that no package has\n"]) + APP

    assert_equal(["ferro-kdl 0.9.1: LICENSE-DEPENDENCIES.md lacks a license text"], faults(files))
  end

  def test_ferro_std_has_the_notices_of_the_standard_library
    files = std(["LICENSE-DEPENDENCIES.md", STD], ["LICENSE-RUST-STANDARD-LIBRARY.html", "<html>"]) + APP

    assert_empty(faults(files, gems: STD_GEM))
  end

  def test_ferro_std_without_the_notices_of_the_standard_library_is_a_fault
    files = std(["LICENSE-DEPENDENCIES.md", STD]) + APP

    assert_equal(["ferro-std 0.1.6: no notices for Rust's standard library"], faults(files, gems: STD_GEM))
  end

  def test_the_unwinder_that_ferro_std_carries_needs_its_license
    files = std(*from_source_with_unwinder) + APP

    assert_equal(["ferro-std 0.1.6: no license of the unwinder"], faults(files, gems: STD_GEM))
  end

  def test_the_unwinder_with_its_license_is_no_fault
    files = std(*from_source_with_unwinder, ["lib/ferro/std/licenses/LICENSE-libunwind.txt", "LLVM"]) + APP

    assert_empty(faults(files, gems: STD_GEM))
  end

  def test_the_app_needs_the_notices_of_what_fledge_adds_and_of_alibi
    files = [["fledge.cfg", ""]] + kdl(["LICENSE-DEPENDENCIES.md", CRATES])

    assert_equal(["the app has no app/LICENSE", "the app has no notices/NOTICES.txt"], faults(files))
  end

  def test_a_folder_with_no_app_is_a_fault
    assert_equal(["no one app in the folder, found 0"], faults([["package.json", "{}"]]))
  end

  private def faults(files, gems: KDL)
    Dir.mktmpdir do |folder|
      files.each do |path, text|
        FileUtils.mkdir_p(File.join(folder, File.dirname(path)))
        File.write(File.join(folder, path), text)
      end

      LicenseNotices.new(gems).faults(folder)
    end
  end

  # ferro-std as it is when compiled on musl, but for the unwinder's license.
  private def from_source_with_unwinder
    [
      ["lib/ferro/std/libgcc_s.so.1", ""],
      ["lib/ferro/std/licenses/LICENSE-DEPENDENCIES.md", STD],
      ["lib/ferro/std/licenses/LICENSE-RUST-STANDARD-LIBRARY.html", "<html>"],
    ]
  end

  private def kdl(*files)
    gem_files("ferro-kdl-0.9.1-arm64-darwin", files)
  end

  private def std(*files)
    gem_files("ferro-std-0.1.6", files)
  end

  private def gem_files(name, files)
    files.map { |path, text| ["lib/ruby/gems/4.1.0/gems/#{name}/#{path}", text] }
  end
end
