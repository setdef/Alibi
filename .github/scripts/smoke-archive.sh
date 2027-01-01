#!/usr/bin/env bash
# Fails unless the `alibi` in ARCHIVE runs with no Ruby in reach.
#
#   smoke-archive.sh ARCHIVE [VERSION]
#
# `alibi --version` has to print VERSION, or when that is left out or empty, as
# in a run that releases nothing, the number in lib/alibi/version.rb.

set -eu

archive=${1:?usage: smoke-archive.sh ARCHIVE [VERSION]}
version=${2:-$(sed -n 's/^ *VERSION = "\([^"]*\)".*/\1/p' "$(dirname "$0")/../../lib/alibi/version.rb")}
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

# The watcher's output goes nowhere, since its sleep outlives it and would hold
# the caller's pipe open.
run() {
  local limit=60 pid watcher
  status=0
  rm -f "$work/timed-out"
  (cd "$work/project" && exec env PATH="$work/empty" "$program" "$@") > "$work/output.txt" 2>&1 &
  pid=$!
  (sleep "$limit"; : > "$work/timed-out"; kill -9 "$pid") > /dev/null 2>&1 &
  watcher=$!
  wait "$pid" || status=$?
  kill "$watcher" > /dev/null 2>&1 || true
  cat "$work/output.txt"
  if [ -e "$work/timed-out" ]; then
    echo "smoke-archive.sh: alibi $* ran longer than $limit seconds" >&2
  fi
}

expect() {
  local wanted=$1
  shift
  run "$@"
  if [ "$status" -ne "$wanted" ]; then
    echo "smoke-archive.sh: alibi $* exited with $status, expected $wanted" >&2
    exit 1
  fi
}

printed=$(expect 0 --version)
case "$printed" in
  "$version" | "alibi $version") echo "alibi --version: $printed" ;;
  *) echo "smoke-archive.sh: alibi --version printed '$printed', expected '$version'" >&2; exit 1 ;;
esac

# The error lists the examples in the archive.
printed=$(expect 2 init smoke.kdl --example none)
case "$printed" in
  *"the examples are "*"rubocop-disable-never"*) echo "alibi init --example: lists its examples" ;;
  *) echo "smoke-archive.sh: alibi init --example none printed '$printed', expected the names of the examples" >&2; exit 1 ;;
esac

# The help comes from a file in the archive.
printed=$(expect 0 --help)
case "$printed" in
  *"Usage: alibi"*) echo "alibi --help: prints its usage" ;;
  *) echo "smoke-archive.sh: alibi --help printed '$printed', expected its usage" >&2; exit 1 ;;
esac
