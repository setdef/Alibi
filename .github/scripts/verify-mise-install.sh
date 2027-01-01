#!/usr/bin/env bash
# Installs release VERSION with the `mise use` command of README.md, and fails
# unless `alibi --version` prints VERSION with no Ruby on the PATH.
#
#   verify-mise-install.sh VERSION
#
# Run it in a folder of its own: mise writes mise.toml there.

set -eu

version=${1:?usage: verify-mise-install.sh VERSION}
root=$(cd "$(dirname "$0")/../.." && pwd)

tool=$(sed -n "s/.*\`mise use '\([^']*\)'\`.*/\1/p" "$root/README.md")
[ -n "$tool" ] || { echo "verify-mise-install.sh: README.md has no mise use command" >&2; exit 1; }

# Ends the command after 120 seconds. The watcher's output goes nowhere, so
# that its sleep holds no pipe.
limited() {
  local pid watcher status=0
  rm -f timed-out
  "$@" &
  pid=$!
  (sleep 120; : > timed-out; kill -9 "$pid") > /dev/null 2>&1 &
  watcher=$!
  wait "$pid" || status=$?
  kill "$watcher" > /dev/null 2>&1 || true
  if [ -e timed-out ]; then
    echo "verify-mise-install.sh: $* ran longer than 120 seconds" >&2
    return 124
  fi
  return "$status"
}

mise=$(command -v mise)
export MISE_TRUSTED_CONFIG_PATHS=$PWD
# By default, mise holds back a release less than 24 hours old, unless the
# command gives its exact version.
limited "$mise" use "$tool@$version"

# The program runs with the folder of mise alone on PATH, plus the folder
# mise adds for the tool.
safe_path=$(dirname "$mise")
if PATH="$safe_path" command -v ruby > /dev/null 2>&1; then
  echo "verify-mise-install.sh: a ruby is on $safe_path, so the run would prove nothing" >&2
  exit 1
fi
printed=$(limited env PATH="$safe_path" "$mise" exec -- alibi --version)
case "$printed" in
  "$version" | "alibi $version") echo "mise exec -- alibi --version: $printed" ;;
  *) echo "verify-mise-install.sh: alibi --version printed '$printed', expected '$version'" >&2; exit 1 ;;
esac
if limited env PATH="$safe_path" "$mise" exec -- ruby -v > /dev/null 2>&1; then
  echo "verify-mise-install.sh: mise put a ruby on PATH" >&2
  exit 1
fi
