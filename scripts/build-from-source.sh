#!/usr/bin/env bash
# Build the zeta-lite wasm artifact FROM SOURCE.
#
# This requires access to the closed Zeta monorepo (github.com/genezhang/zeta),
# which is NOT part of this repository. It is provided for maintainers and others
# who have engine-source access under NDA; ordinary users should use
# scripts/fetch-artifact.sh to pull the published (free) binary.
#
# It reproduces crates/zeta-wasm/npm/build-npm.sh from the monorepo, emitting the
# web-target build into this repo's playground/pkg-web/.
#
# Usage:
#   ZETA_REPO=/path/to/zeta ./scripts/build-from-source.sh
#
# Requires: the monorepo checkout, rustup wasm32-unknown-unknown target, and a
# wasm-bindgen CLI whose version matches the monorepo's Cargo.lock.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$here/.." && pwd)"
dest="$root/playground/pkg-web"

repo="${ZETA_REPO:-}"
if [[ -z "$repo" || ! -d "$repo/crates/zeta-wasm" ]]; then
  echo "!! Set ZETA_REPO to a checkout of the closed Zeta monorepo." >&2
  echo "   e.g. ZETA_REPO=/home/you/zeta $0" >&2
  exit 1
fi

# The monorepo's own packaging script, so that this is the build that ships: its size
# flags and time-zone list, and the license files. It stops when the third-party
# notices are out of date.
crate="$repo/crates/zeta-wasm"
bash "$crate/npm/build-npm.sh"

# Emptied first: a build-info.json of an earlier fetch would name another build.
rm -rf "$dest"; mkdir -p "$dest"
cp -r "$crate/npm/pkg-web/." "$dest/"
echo "==> done. Artifact in $dest"
