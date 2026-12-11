# Shared by stage.sh and seed.sh: network selection and the
# simulate-then-broadcast call that records every receipt.
#
# Every call is first run with `-simulate only`; its gas is used to size the
# real transaction (gas used + 20 %, fee = gas wanted / 1000 + 1 ugnot, the
# +1 covering the fee's integer rounding). A call the simulation refuses is
# then sent with `-simulate skip`, so the chain records the failed
# transaction and it gets a hash.
#
# Needs: NET (local|onyx), KEYHOME, OUT; optional PASSFILE, GNOKEY.

LIB_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GNOKEY="${GNOKEY:-$LIB_ROOT/.tools/bin/gnokey}"
SB="gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"
SHOP="gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/shop"
case "${NET:?}" in
local) REMOTE="${REMOTE:-127.0.0.1:26657}"; CHAINID="dev" ;;
onyx) REMOTE="https://rpc.onyx.testnets.gno.land:443"; CHAINID="onyx-1" ;;
mainnet) REMOTE="https://rpc.gno.land:443"; CHAINID="gnoland-1" ;;
*) echo "unknown network $NET" >&2; exit 2 ;;
esac
KEYHOME="${KEYHOME:?set KEYHOME}"

pass() { if [ -n "${PASSFILE:-}" ]; then head -1 "$PASSFILE"; else echo; fi; }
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
	if [ -z "$used" ] || [ "$used" = 0 ]; then return 0; fi
	WANT=$(( used * 12 / 10 )); FEE="$(( WANT / 1000 + 1 ))ugnot"
	local mode=test
	if grep -q '^Data:' <<<"$sim"; then mode=skip; fi # a refused call: put it on chain anyway
	echo "\$ (same call) -gas-wanted $WANT -gas-fee $FEE -simulate $mode -broadcast" | tee -a "$OUT"
	tx "$who" "$mode" "$@" | grep -v '^Enter password' | sed -n '1,/^TX HASH/p;/^Data:/p' | grep -v '^Msg Traces\|^ *[0-9] \|^Stack\|^Stacktrace\|^panic\|^[A-Za-z]* at \|^\.\.\.' | tee -a "$OUT"
}

# last_id: the id printed by the most recent Post or Notify in $OUT
last_id() { sed -n 's/^(\([0-9]*\) uint64)$/\1/p' "$OUT" | tail -1; }
