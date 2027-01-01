#!/usr/bin/env bash
# Builds PLATFORM's archive and packages into OUTPUT_DIR: the files of the
# GitHub release, the gems among them, into its release/, the npm packages into
# npm/, and the wheel into wheels/. Run it from a fresh checkout, since Fledge
# packs every file that git doesn't ignore.
#
#   build-archive.sh PLATFORM OUTPUT_DIR

set -eu

platform=${1:?usage: build-archive.sh PLATFORM OUTPUT_DIR}
output=${2:?usage: build-archive.sh PLATFORM OUTPUT_DIR}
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

export BUNDLE_PATH=${BUNDLE_PATH:-${TMPDIR:-/tmp}/alibi-bundle}
export BUNDLE_WITHOUT=check
case "$platform" in
  *-musl)
    # bundle install would compile the Ferro gems for this Ruby, and fledge
    # build compiles them again for the app's. Install Fledge's gem alone, the
    # file that Gemfile.lock has the checksum of.
    fledge=$(sed -n 's/^    fledge (\([0-9.]*\))$/\1/p' Gemfile.lock)
    gems=$(mktemp -d)
    gem=fledge-$fledge-$platform.gem
    sha256=$(sed -n "s/^  fledge ($fledge-$platform) sha256=//p" Gemfile.lock)
    (cd "$gems" && gem fetch fledge --version "$fledge" --platform "$platform")
    echo "$sha256  $gems/$gem" | sha256sum -c -
    gem install --local "$gems/$gem"
    run_fledge=fledge ;;
  *)
    bundle install
    run_fledge="bundle exec fledge" ;;
esac
# Under tmp/, which git ignores and RuboCop skips.
$run_fledge build --target "$platform" --out tmp/dist

mkdir -p "$output/release" "$output/npm" "$output/wheels"
# Every build writes the gem and the npm package that are for every platform,
# the same from each, so one copy of each is left when the builds are merged.
cp "tmp/dist/alibi-$platform.$extension" tmp/dist/*.gem "$output/release/"
cp tmp/dist/*.tgz "$output/npm/"
cp tmp/dist/*.whl "$output/wheels/"
echo "build-archive.sh: wrote:"
find "$output" -type f
