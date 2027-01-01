#!/bin/sh
# Builds the archive for a musl platform in Alpine's Ruby image.
#
#   build-archive-alpine.sh PLATFORM VERSION OUTPUT_DIR

set -eu

# Fledge needs git, for its gem, and binutils and tar, for its license audit.
apk add --no-cache bash git binutils tar build-base pkgconf
git config --global --add safe.directory "$PWD"
exec bash .github/scripts/build-archive.sh "$@"
