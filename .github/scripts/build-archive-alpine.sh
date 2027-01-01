#!/bin/sh
# Builds the archive for a musl platform in Alpine's Ruby image.
#
#   build-archive-alpine.sh PLATFORM VERSION OUTPUT_DIR

set -eu

# Fledge needs git, for its gem, and binutils and tar, for its license audit.
# The Ferro gems compile with the rest, and with rustup's rustc, since
# Alpine's has no shared std.
apk add --no-cache bash git binutils tar build-base pkgconf clang-dev lld rustup
# The release that every Ferro gem builds with. Their extconf.rb refuses
# another, and says which, so change this with the gems.
rustup-init -y --no-modify-path --profile minimal --default-toolchain 1.100.1
export PATH="$HOME/.cargo/bin:$PATH"
git config --global --add safe.directory "$PWD"
exec bash .github/scripts/build-archive.sh "$@"
