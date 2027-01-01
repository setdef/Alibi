#!/usr/bin/env bash
# Builds PLATFORM's archive into OUTPUT_DIR. Run it from a fresh checkout, since
# Fledge packs every file that git doesn't ignore. It changes files there: don't
# commit them.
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

export BUNDLE_PATH=${BUNDLE_PATH:-${TMPDIR:-/tmp}/alibi-bundle}
export BUNDLE_WITHOUT=check
case "$platform" in
  *-musl)
    # The std that ferro-std carries needs libgcc_s.so.1, which a plain Alpine
    # lacks. Only the musl build lists it, since fledge build refuses the entry
    # for glibc: https://github.com/setdef/Fledge/issues/736
    printf '\nlinux {\n  system-libraries "libgcc_s.so.1"\n}\n' >> fledge.kdl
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

mkdir -p "$output"
cp "tmp/dist/alibi-$platform.$extension" "$output/"
echo "build-archive.sh: wrote $output/alibi-$platform.$extension"
