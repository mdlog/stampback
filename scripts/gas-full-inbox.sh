#!/usr/bin/env bash
# Measures Post's gas as one inbox fills to InboxCap (64): eight senders leave eight postcards each in one inbox on a
# throwaway local gnodev, then a 65th post is refused and one postcard is picked up from the full inbox. Every
# figure is gnokey's own GAS USED / STORAGE DELTA from a broadcast transaction.
#
# The first row is the same call as onyx-1 receipt 3 (same text, same TTL, empty realm); the transcript prints both,
# so the local curve can be read against onyx-1.
#
#   scripts/gas-full-inbox.sh        # writes evidence/transcripts/gas-full-inbox.txt
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/evidence/transcripts/gas-full-inbox.txt}"
GNOKEY="$ROOT/.tools/bin/gnokey"
GNODEV="$ROOT/.tools/bin/gnodev"
SB="gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
RPC="127.0.0.1:26757"
WORK="$(mktemp -d)"
KEYS="$WORK/keys"
DEV_PID=""
cleanup() {
	if [ -n "$DEV_PID" ]; then kill "$DEV_PID" 2>/dev/null || true; wait "$DEV_PID" 2>/dev/null || true; fi
	rm -rf "${WORK:?}"
}
trap cleanup EXIT

# Throwaway keys with an empty password: they exist only on this local chain.
NAMES=(to s1 s2 s3 s4 s5 s6 s7 s8)
for k in "${NAMES[@]}"; do echo | "$GNOKEY" add -home "$KEYS" -nobackup -quiet -insecure-password-stdin "$k" >/dev/null; done
addr() { "$GNOKEY" list -home "$KEYS" | sed -n "s/^[0-9]*\. $1 ([a-z]*) - addr: \(g1[a-z0-9]*\) .*/\1/p"; }
premine=(); for k in "${NAMES[@]}"; do premine+=(-add-account "$(addr "$k")=100000000000ugnot"); done

"$GNODEV" local -no-web -node-rpc-listener "$RPC" "${premine[@]}" "$ROOT/realm" "$ROOT/example/shop" >"$WORK/gnodev.log" 2>&1 &
DEV_PID=$!
for _ in $(seq 1 180); do
	if "$GNOKEY" query vm/qrender -data "$SB:" -remote "$RPC" >/dev/null 2>&1; then break; fi
	sleep 1
done
"$GNOKEY" query vm/qrender -data "$SB:" -remote "$RPC" >/dev/null || { tail -20 "$WORK/gnodev.log"; exit 1; }

# tx <signer> <mode> <func> [args...]
tx() {
	local who=$1 mode=$2 fn=$3; shift 3
	local args=(); for a in "$@"; do args+=(-args "$a"); done
	echo | "$GNOKEY" maketx call -pkgpath "$SB" -func "$fn" "${args[@]}" -gas-wanted 200000000 -gas-fee 200001ugnot \
		-simulate "$mode" -broadcast -chainid dev -remote "$RPC" -home "$KEYS" -insecure-password-stdin "$who" 2>&1 || true
}
field() { sed -n "s/^$1: *\(-\?[0-9]*\).*/\1/p" <<<"$2" | head -1; }

TO="$(addr to)"
TEXT="Saved you a seat by the fire. Bring the dice."
{
	echo "# Post gas as one inbox fills to 64 (local gnodev from $("$ROOT/.tools/bin/gno" version 2>/dev/null | head -1), $(date -u '+%Y-%m-%d %H:%M UTC'))"
	echo "# 8 senders x 8 postcards, round robin, $(( ${#TEXT} ))-byte text, 72 h; every row is a broadcast transaction"
	echo
	echo "| waiting before | sender | gas used | storage delta |"
	echo "|---:|---|---:|---:|"
} | tee "$OUT"

n=0; first_id=""
for round in 1 2 3 4 5 6 7 8; do
	for i in 1 2 3 4 5 6 7 8; do
		out="$(tx "s$i" test Post "$TO" "$TEXT" 72)"
		gas="$(field 'GAS USED' "$out")"; delta="$(field 'STORAGE DELTA' "$out")"
		[ -n "$gas" ] && grep -q '^OK!' <<<"$out" || { echo "post $n by s$i failed:"; echo "$out" | head -20; exit 1; }
		[ -z "$first_id" ] && first_id="$(sed -n 's/^(\([0-9]*\) uint64)$/\1/p' <<<"$out")"
		echo "| $n | s$i | $gas | $delta |" | tee -a "$OUT"
		n=$((n + 1))
	done
done

{
	echo
	echo "## The 65th post (refused, simulated)"
	tx s1 only Post "$TO" "$TEXT" 72 | sed -n '/^GAS USED\|^Data:/p'
	echo
	echo "## PickUp #$first_id from the full inbox (broadcast)"
	tx to test PickUp "$first_id" | sed -n '/^GAS USED\|^STORAGE\|^TOTAL/p'
	echo
	echo "## Fit over the 64 posts (least squares)"
	awk -F'|' '/^\| [0-9]+ \| s[0-9] \|/ {x=$2+0; y=$4+0; n++; sx+=x; sy+=y; sxx+=x*x; sxy+=x*y}
		END {b=(n*sxy-sx*sy)/(n*sxx-sx*sx); a=(sy-b*sx)/n; printf "gas used = %.0f + %.0f x (postcards already waiting), %d posts\n", a, b, n}' "$OUT"
	echo
	echo "## The first row against onyx-1"
	echo "local, row 0:            $(awk -F'|' '/^\| 0 \| s1 \|/ {print $4+0}' "$OUT") gas"
	echo "onyx-1 receipt 3:        $(awk '/^### 1\./{f=1;next} /^### /{f=0} f&&/^GAS USED/{v=$3} END{print v}' "$ROOT/evidence/onyx/03-stage.txt") gas (same text and TTL, empty realm; evidence/onyx/03-stage.txt)"
} | tee -a "$OUT"
echo "transcript: $OUT"
