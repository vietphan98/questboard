#!/usr/bin/env bash
set -euo pipefail

REMOTE="${REMOTE:-http://127.0.0.1:26657}"
CHAINID="${CHAINID:-dev}"
PKG="${PKG:-gno.land/r/g1cutwg8cgpttefz37d7ylkd6grxux6j6c7fk2mt/questboard}"
PATRON_KEY="${PATRON_KEY:-tavern}"
PATRON_PASS_FILE="${PATRON_PASS_FILE:-}"

pass_for() {
  if [[ "$1" == "$PATRON_KEY" && -n "$PATRON_PASS_FILE" ]]; then
    cat "$PATRON_PASS_FILE"
  else
    echo ""
  fi
}

call() {
  local key="$1" send="$2" fn="$3"
  shift 3
  local args=()
  for a in "$@"; do args+=(-args "$a"); done
  local sendflag=()
  [[ -n "$send" ]] && sendflag=(-send "$send")
  pass_for "$key" | gnokey maketx call -pkgpath "$PKG" -func "$fn" "${args[@]}" "${sendflag[@]}" \
    -gas-fee "${GAS_FEE:-30000ugnot}" -gas-wanted 30000000 -max-deposit 5000000ugnot \
    -chainid "$CHAINID" -remote "$REMOTE" -insecure-password-stdin "$key" 2>&1 | grep -E "^\(|^OK|rror|panic" | head -2 || true
  sleep "${TX_PAUSE:-6}"
}

addr() { gnokey list | awk -v k="$1" '$2==k {for(i=1;i<=NF;i++) if($i=="addr:") print $(i+1)}'; }

MIRA=$(addr qb-mira); BRAM=$(addr qb-bram); TILDA=$(addr qb-tilda); ORIN=$(addr qb-orin)

call qb-mira 3000000ugnot PostQuest "Translate the Gno getting-started guide to Vietnamese" "Translate docs.gno.land/builders/getting-started into Vietnamese, keep code blocks untouched, and open a PR to a public repo." 14
call qb-bram 1000000ugnot Fund 1
call qb-tilda "" Submit 1 "https://example.com/demo/gno-getting-started-vi" "Full translation, reviewed by a native speaker"
call qb-mira "" Award 1 "$TILDA"

call "$PATRON_KEY" 5000000ugnot PostQuest "Build a GRC20 faucet realm with per-address rate limits" "A realm that drips a GRC20 token, at most once per address per day, with a Render page showing remaining supply." 10
call qb-orin 2000000ugnot Fund 2
call qb-bram "" Submit 2 "https://example.com/demo/grc20-faucet" "Deployed under my namespace, tests included"

call qb-orin 2000000ugnot PostQuest "Find a bug in my GRC721 realm" "Report any way to mint, transfer or burn a token you do not own. Include a failing test." 21
call qb-mira 500000ugnot Fund 3
call qb-tilda "" Submit 3 "https://example.com/demo/grc721-approval-bug" "SetApprovalForAll does not check the owner"
call qb-orin "" Award 3 "$TILDA"

call qb-mira 1000000ugnot PostQuest "Write a realm security checklist" "One page, ten items, each with a short Gno example." 7
call qb-bram "" Submit 4 "https://example.com/demo/realm-security-checklist" ""
call qb-mira "" Award 4 "$BRAM"

call qb-bram 1500000ugnot PostQuest "Record a 3-minute gnodev tutorial" "Screen recording from install to first realm call, with voice or captions." 7

call qb-tilda 800000ugnot PostQuest "Draw a pixel-art gnome mascot for the tavern" "PNG, 64x64 and 256x256, transparent background, CC0." 5
call qb-orin 300000ugnot Fund 6
