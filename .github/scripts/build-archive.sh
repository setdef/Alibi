#!/usr/bin/env bash
# Builds this platform's archive into OUTPUT_DIR. Run it from a fresh checkout,
# since Fledge packs the whole folder. It changes files there: don't commit them.
#
#   build-archive.sh PLATFORM VERSION OUTPUT_DIR

set -eu

platform=${1:?usage: build-archive.sh PLATFORM VERSION OUTPUT_DIR}
version=${2:?usage: build-archive.sh PLATFORM VERSION OUTPUT_DIR}
output=${3:?usage: build-archive.sh PLATFORM VERSION OUTPUT_DIR}
case "$platform" in
  arm64-darwin | x86_64-linux | aarch64-linux | x86_64-linux-musl | aarch64-linux-musl) extension=tar.gz ;;
  x64-mingw-ucrt) extension=zip ;;
  *) echo "build-archive.sh: unknown platform $platform" >&2; exit 2 ;;
esac

root=$(cd "$(dirname "$0")/../.." && pwd)
cd "$root"

found=$(git status --porcelain --ignored)
if [ -n "$found" ]; then
  echo "build-archive.sh: $root is not a fresh checkout; git status --porcelain --ignored lists:" >&2
  printf '%s\n' "$found" >&2
  exit 1
fi

"$root/.github/scripts/stamp-version.sh" "$version"

# Fledge refuses a system library that fledge.yml doesn't list, which the musl
# gems of ferro-kdl and ferro-usage_lib link, and one it lists that no gem
# needs, as in the glibc builds.
case "$platform" in
  *-musl) printf 'linux:\n  system_libraries:\n    - libgcc_s.so.1\n' >> fledge.yml ;;
esac

export BUNDLE_PATH=${BUNDLE_PATH:-${TMPDIR:-/tmp}/alibi-bundle}
export BUNDLE_WITHOUT=check
bundle install
bundle exec rake -f tasks/build.rake build

# Fledge builds for the platform it runs on, whatever PLATFORM says.
archive=build/dist/alibi-$platform.$extension
if [ ! -f "$archive" ]; then
  echo "build-archive.sh: expected $archive; build/dist holds:" >&2
  ls build/dist >&2
  exit 1
fi

mkdir -p "$output"
cp "$archive" "$output/"
echo "build-archive.sh: wrote $output/alibi-$platform.$extension"
