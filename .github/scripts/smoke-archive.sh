#!/usr/bin/env bash
# Fails unless the `alibi` in ARCHIVE runs with no Ruby in reach.
#
#   smoke-archive.sh ARCHIVE [VERSION]
#
# `alibi --version` has to print VERSION, or when that is left out or empty, as
# in a run that releases nothing, the number in lib/alibi/version.rb.

set -eu

archive=${1:?usage: smoke-archive.sh ARCHIVE [VERSION]}
root=$(cd "$(dirname "$0")/../.." && pwd)
version=${2:-$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$root/lib/alibi/version.rb")}
[ -n "$version" ] || { echo "smoke-archive.sh: lib/alibi/version.rb has no VERSION line" >&2; exit 1; }
case "$archive" in /* | [A-Za-z]:*) ;; *) archive=$PWD/$archive ;; esac
[ -f "$archive" ] || { echo "smoke-archive.sh: no file $archive" >&2; exit 1; }

work=$(mktemp -d "${TMPDIR:-/tmp}/alibi-smoke.XXXXXX")
trap 'rm -rf "$work"' EXIT
mkdir "$work/unpacked" "$work/empty" "$work/project"

case "$archive" in
  *.tar.gz) tar -xzf "$archive" -C "$work/unpacked" ;;
  *.zip)
    powershell.exe -NoProfile -NonInteractive -Command \
      "Expand-Archive -LiteralPath '$(cygpath -w "$archive")' -DestinationPath '$(cygpath -w "$work/unpacked")'" ;;
  *) echo "smoke-archive.sh: $archive is neither .tar.gz nor .zip" >&2; exit 2 ;;
esac

folders=$(find "$work/unpacked" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')
if [ "$folders" -ne 1 ]; then
  echo "smoke-archive.sh: $archive does not unpack to one top folder" >&2
  exit 1
fi

program=
for candidate in "$work"/unpacked/*/alibi "$work"/unpacked/*/alibi.exe; do
  [ -f "$candidate" ] && program=$candidate
done
[ -n "$program" ] || { echo "smoke-archive.sh: no alibi program in $archive" >&2; exit 1; }

# An empty PATH puts no Ruby in reach.
cd "$work/project"
"$root/.github/scripts/smoke-command.sh" "$version" env PATH="$work/empty" "$program"
