#!/usr/bin/env bash
set -euo pipefail

KEY="${KEY:-tavern}"
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
CHAINID="${CHAINID:-onyx-1}"
PKG="${PKG:-gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard}"
PASS_FILE="${PASS_FILE:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

password() { if [[ -n "$PASS_FILE" ]]; then cat "$PASS_FILE"; else echo ""; fi; }

password | gnokey maketx addpkg \
  -pkgpath "$PKG" \
  -pkgdir "$ROOT/r/questboard" \
  -gas-fee 1000000ugnot -gas-wanted 100000000 -max-deposit 50000000ugnot \
  -chainid "$CHAINID" -remote "$REMOTE" \
  -insecure-password-stdin "$KEY"
