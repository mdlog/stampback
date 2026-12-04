#!/usr/bin/env bash
# Run Stampback's main flow against a node and record every receipt.
#
#   scripts/stage.sh local   # gnodev on 127.0.0.1:26657 (chain id "dev")
#   scripts/stage.sh onyx    # onyx-1
#
# Every call is first run with `-simulate only`; its gas is used to size the
# real transaction (gas used + 20 %, fee = gas wanted / 1000 + 1 ugnot, the
# +1 covering the fee's integer rounding). The intruder's call is then sent
# with `-simulate skip`, so the chain records the failed transaction and it
# gets a hash.
#
# Environment:
#   KEYHOME     gnokey home holding the keys        (required)
#   SENDER      key name that posts                  (default alice)
#   ADDRESSEE   key name the postcards are for       (default bob)
#   INTRUDER    key name that tries to steal one     (default mallory)
#   PASSFILE    file with the keybase password       (default: empty password)
#   OUT         transcript file                      (default evidence/transcripts/stage-<net>.txt)
set -euo pipefail

NET="${1:?usage: stage.sh local|onyx}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GNOKEY="${GNOKEY:-$ROOT/.tools/bin/gnokey}"
SB="gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
SHOP="gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/shop"
case "$NET" in
local) REMOTE="127.0.0.1:26657"; CHAINID="dev" ;;
onyx) REMOTE="https://rpc.onyx.testnets.gno.land:443"; CHAINID="onyx-1" ;;
*) echo "unknown network $NET" >&2; exit 2 ;;
esac
KEYHOME="${KEYHOME:?set KEYHOME}"
SENDER="${SENDER:-alice}"; ADDRESSEE="${ADDRESSEE:-bob}"; INTRUDER="${INTRUDER:-mallory}"
OUT="${OUT:-$ROOT/evidence/transcripts/stage-$NET.txt}"

pass() { if [ -n "${PASSFILE:-}" ]; then cat "$PASSFILE"; else echo; fi; }
addr() { "$GNOKEY" list -home "$KEYHOME" | sed -n "s/^[0-9]*\. $1 ([a-z]*) - addr: \(g1[a-z0-9]*\) .*/\1/p"; }

# tx <signer> <simulate-mode> <pkgpath> <func> [args...]: prints gnokey's output
tx() {
	local who=$1 mode=$2 pkg=$3 fn=$4; shift 4
	local args=(); for a in "$@"; do args+=(-args "$a"); done
	pass | "$GNOKEY" maketx call -pkgpath "$pkg" -func "$fn" "${args[@]}" \
		-gas-fee "$FEE" -gas-wanted "$WANT" -simulate "$mode" -broadcast \
		-chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" -insecure-password-stdin "$who" 2>&1 || true
}

# call <label> <signer> <pkgpath> <func> [args...]: simulate, size, broadcast, record
call() {
	local label=$1 who=$2; shift 2
	WANT=100000000; FEE=100001ugnot
	local sim used
	sim="$(tx "$who" only "$@")"
	used="$(sed -n 's/^GAS USED: *\([0-9]*\).*/\1/p' <<<"$sim" | head -1)"
	{
		echo; echo "### $label"
		echo "\$ gnokey maketx call -pkgpath $1 -func $2 $(printf -- '-args %q ' "${@:3}")-simulate only  # signer: $who"
		sed -n '/^GAS USED\|^STORAGE\|^TOTAL\|^Data:/p' <<<"$sim"
	} | tee -a "$OUT"
	if [ -z "$used" ]; then return 0; fi
	WANT=$(( used * 12 / 10 )); FEE="$(( WANT / 1000 + 1 ))ugnot"
	local mode=test
	if grep -q '^Data:' <<<"$sim"; then mode=skip; fi # a refused call: put it on chain anyway
	echo "\$ (same call) -gas-wanted $WANT -gas-fee $FEE -simulate $mode -broadcast" | tee -a "$OUT"
	tx "$who" "$mode" "$@" | grep -v '^Enter password' | sed -n '1,/^TX HASH/p;/^Data:/p' | grep -v '^Msg Traces\|^ *[0-9] \|^Stack\|^Stacktrace\|^panic\|^PickUp at\|^\.\.\.' | tee -a "$OUT"
}

S="$(addr "$SENDER")"; A="$(addr "$ADDRESSEE")"; I="$(addr "$INTRUDER")"
{
	echo "# Stampback on $NET ($CHAINID), $(date -u '+%Y-%m-%d %H:%M UTC')"
	echo "sender $SENDER = $S"; echo "addressee $ADDRESSEE = $A"; echo "intruder $INTRUDER = $I"
} | tee "$OUT"

call "1. $SENDER posts a postcard to $ADDRESSEE" "$SENDER" "$SB" Post "$A" "Saved you a seat by the fire. Bring the dice." 72
ID="$(sed -n 's/^(\([0-9]*\) uint64)$/\1/p' "$OUT" | tail -1)"
call "2. $INTRUDER tries to pick it up (refused)" "$INTRUDER" "$SB" PickUp "$ID"
call "3. $ADDRESSEE picks it up (the refund goes to $ADDRESSEE)" "$ADDRESSEE" "$SB" PickUp "$ID"
call "4. $SENDER posts one that expires in an hour (to reclaim later)" "$SENDER" "$SB" Post "$A" "If you don't come for this one, I'll take it back." 1
call "5. $ADDRESSEE orders from the example shop, which leaves a postcard through Notify" "$ADDRESSEE" "$SHOP" Order "a tavern mug"
echo; echo "transcript: $OUT"
