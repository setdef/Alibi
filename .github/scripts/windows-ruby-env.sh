#!/bin/sh
# Gives a job what RubyInstaller's `ridk enable` and ruby/setup-ruby would.

set -eu

: "${MSYS2_PATH:?mise.toml sets no MSYS2_PATH}"
msys2=$(cygpath -u "$MSYS2_PATH")
# This locale can't start under another MSYS2's bash.
locale=$("$msys2/usr/bin/locale" -uU || true)
case "$locale" in *UTF-8*) ;; *) locale=C ;; esac
mingw=$(cygpath -w "$msys2/${MSYSTEM_PREFIX:?.config/mise/windows-ARCH.env sets no MSYSTEM_PREFIX}/bin")

# TMP is a short 8.3 path, which some gems' builds can't use.
{
  echo "TMPDIR=$RUNNER_TEMP"
  echo "HOME=$USERPROFILE"
  echo "MSYS2_PATH_TYPE=inherit"
  echo "LANG=$locale"
} >> "$GITHUB_ENV"

# GITHUB_PATH puts each later line ahead of the earlier ones.
{
  cygpath -w "$msys2/usr/bin"
  echo "$mingw"
} >> "$GITHUB_PATH"
