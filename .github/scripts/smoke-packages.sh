#!/usr/bin/env bash
# Fails unless PLATFORM's gem, npm packages, and wheel each install into a
# project, and the command that README.md gives then runs alibi. Takes the
# packages from PACKAGES, which has release/, npm/, and wheels/, as
# build-archive.sh writes them. Needs bundle, npm, and uv.
#
#   smoke-packages.sh PLATFORM PACKAGES [VERSION]
#
# `alibi --version` has to print VERSION, or when that is left out or empty, as
# in a run that releases nothing, the number in lib/alibi/version.rb.

set -eu

platform=${1:?usage: smoke-packages.sh PLATFORM PACKAGES [VERSION]}
packages=$(cd "${2:?usage: smoke-packages.sh PLATFORM PACKAGES [VERSION]}" && pwd)
root=$(cd "$(dirname "$0")/../.." && pwd)
version=${3:-$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$root/lib/alibi/version.rb")}
[ -n "$version" ] || { echo "smoke-packages.sh: lib/alibi/version.rb has no VERSION line" >&2; exit 1; }
case "$platform" in
  arm64-darwin) npm_platform=darwin-arm64 ;;
  x86_64-linux) npm_platform=linux-x64 ;;
  aarch64-linux) npm_platform=linux-arm64 ;;
  x86_64-linux-musl) npm_platform=linux-x64-musl ;;
  aarch64-linux-musl) npm_platform=linux-arm64-musl ;;
  x64-mingw-ucrt) npm_platform=win32-x64 ;;
  *) echo "smoke-packages.sh: unknown platform $platform" >&2; exit 2 ;;
esac

work=$(mktemp -d "${TMPDIR:-/tmp}/alibi-packages.XXXXXX")
trap 'rm -rf "$work"' EXIT
smoke=$root/.github/scripts/smoke-command.sh

echo "== gem"
mkdir -p "$work/gem/vendor/cache"
cd "$work/gem"
# Every platform's gem, and the one for any other platform, so that Bundler has
# to choose.
cp "$packages"/release/*.gem vendor/cache/
printf 'source "https://rubygems.org"\ngem "alibi", group: :development\n' > Gemfile
unset BUNDLE_FROZEN BUNDLE_GEMFILE BUNDLE_WITHOUT
export BUNDLE_PATH="$work/bundle"
# --local keeps Bundler off the network: it takes the gem from vendor/cache.
bundle install --local
"$smoke" "$version" bundle exec alibi

echo "== npm"
mkdir "$work/npm"
cd "$work/npm"
cp "$packages"/npm/setdef-alibi-"$npm_platform"-[0-9]*.tgz "$packages"/npm/setdef-alibi-[0-9]*.tgz .
printf '{"name": "smoke", "version": "1.0.0", "private": true}\n' > package.json
export npm_config_cache="$work/npm-cache"
# The main package lists the platforms' packages as optional, and offline npm
# goes on without the ones this platform doesn't take.
export npm_config_offline=true
npm install --save-dev --no-audit --no-fund ./*.tgz
# README.md's command. A flag of npx's before the name, such as --no, would have
# npx take --version for itself.
"$smoke" "$version" npx alibi

echo "== wheel"
mkdir "$work/wheel" "$work/wheel/wheels"
cd "$work/wheel"
cp "$packages"/wheels/*.whl wheels/
printf '[project]\nname = "smoke"\nversion = "1.0.0"\nrequires-python = ">=3.10"\n' > pyproject.toml
export UV_CACHE_DIR="$work/uv-cache" UV_FIND_LINKS="$work/wheel/wheels" UV_NO_INDEX=1 UV_OFFLINE=1
uv add --dev setdef-alibi
"$smoke" "$version" uv run alibi
