#!/usr/bin/env bash
# Fails unless each archive and package holds the license notices of what is in
# it. Needs ruby, tar, and unzip. Reads the Ferro gems from Gemfile.lock.
#
#   check-notices.sh FILE...

set -eu

[ "$#" -gt 0 ] || { echo "usage: check-notices.sh FILE..." >&2; exit 2; }
root=$(cd "$(dirname "$0")/../.." && pwd)

work=$(mktemp -d "${TMPDIR:-/tmp}/alibi-notices.XXXXXX")
trap 'rm -rf "$work"' EXIT

for file in "$@"; do
  rm -rf "$work/unpacked"
  mkdir "$work/unpacked"
  case "$file" in
    *.tar.gz | *.tgz) tar -xzf "$file" -C "$work/unpacked" ;;
    *.zip | *.whl) unzip -q "$file" -d "$work/unpacked" ;;
    *.gem)
      tar -xf "$file" -C "$work" data.tar.gz
      tar -xzf "$work/data.tar.gz" -C "$work/unpacked" ;;
    *) echo "check-notices.sh: $file is not an archive or a package" >&2; exit 2 ;;
  esac
  ruby -e 'require ARGV.fetch(0)
    faults = LicenseNotices.new(LicenseNotices.locked(File.read(ARGV.fetch(1)))).faults(ARGV.fetch(2))
    abort(faults.map { |fault| "check-notices.sh: #{ARGV.fetch(3)}: #{fault}" }.join("\n")) unless faults.empty?' \
    "$root/tasks/license_notices" "$root/Gemfile.lock" "$work/unpacked" "$file"
  echo "check-notices.sh: $file holds its notices"
done
