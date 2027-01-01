#!/usr/bin/env bash
# Fails unless COMMAND, which starts an installed alibi, runs it. Run it in the
# folder of a project.
#
#   smoke-command.sh VERSION COMMAND...
#
# `alibi --version` has to print VERSION.

set -eu

version=${1:?usage: smoke-command.sh VERSION COMMAND...}
shift
[ "$#" -gt 0 ] || { echo "usage: smoke-command.sh VERSION COMMAND..." >&2; exit 2; }
command=("$@")

work=$(mktemp -d "${TMPDIR:-/tmp}/alibi-smoke.XXXXXX")
trap 'rm -rf "$work"' EXIT

# The watcher's output goes nowhere, since its sleep outlives it and would hold
# the caller's pipe open.
run() {
  local limit=60 pid watcher
  status=0
  rm -f "$work/timed-out"
  "${command[@]}" "$@" > "$work/output.txt" 2>&1 &
  pid=$!
  (sleep "$limit"; : > "$work/timed-out"; kill -9 "$pid") > /dev/null 2>&1 &
  watcher=$!
  wait "$pid" || status=$?
  kill "$watcher" > /dev/null 2>&1 || true
  cat "$work/output.txt"
  if [ -e "$work/timed-out" ]; then
    echo "smoke-command.sh: alibi $* ran longer than $limit seconds" >&2
  fi
}

expect() {
  local wanted=$1
  shift
  run "$@"
  if [ "$status" -ne "$wanted" ]; then
    echo "smoke-command.sh: alibi $* exited with $status, expected $wanted" >&2
    exit 1
  fi
}

printed=$(expect 0 --version)
case "$printed" in
  "$version" | "alibi $version") echo "alibi --version: $printed" ;;
  *) echo "smoke-command.sh: alibi --version printed '$printed', expected '$version'" >&2; exit 1 ;;
esac

# The error lists the examples that come with alibi.
printed=$(expect 2 init smoke.kdl --example none)
case "$printed" in
  *"the examples are "*"rubocop-disable-never"*) echo "alibi init --example: lists its examples" ;;
  *) echo "smoke-command.sh: alibi init --example none printed '$printed', expected the names of the examples" >&2; exit 1 ;;
esac

# The help comes from a file that comes with alibi.
printed=$(expect 0 --help)
case "$printed" in
  *"Usage: alibi"*) echo "alibi --help: prints its usage" ;;
  *) echo "smoke-command.sh: alibi --help printed '$printed', expected its usage" >&2; exit 1 ;;
esac
