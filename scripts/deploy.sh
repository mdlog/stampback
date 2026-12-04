#!/usr/bin/env bash
# Deploys the realm and the example shop with `gnokey maketx addpkg`, each sized by a simulation first, and records
# both receipts.
#
#   KEYHOME=<gnokey home> scripts/deploy.sh local|onyx <key name>
#
# A path under gno.land/r/<address>/ can only be added by that address. When <key> is not the address in the module
# paths (g107eem5…, the onyx-1 deployment), both packages are copied and re-pathed to the key's own namespace first,
# so anyone can deploy their own copy. The copies keep every file, tests included, as the onyx-1 deployment did.
#
# Environment: KEYHOME (required), PASSFILE (default: empty password), OUT (default evidence/transcripts/deploy-<net>.txt),
# REMOTE (overrides the node address).
set -euo pipefail

NET="${1:?usage: deploy.sh local|onyx <key>}"
KEY="${2:?usage: deploy.sh local|onyx <key>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/evidence/transcripts/deploy-$NET.txt}"
# shellcheck source=lib.sh
. "$ROOT/scripts/lib.sh"

NS_OLD="g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx"
ADDR="$(addr "$KEY")"
[ -n "$ADDR" ] || { echo "no key named $KEY in $KEYHOME" >&2; exit 2; }
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK:?}"' EXIT
cp -r "$ROOT/realm" "$WORK/v1"
cp -r "$ROOT/example/shop" "$WORK/shop"
if [ "$ADDR" != "$NS_OLD" ]; then
	grep -rl "gno.land/r/$NS_OLD/" "$WORK" | xargs sed -i "s#gno.land/r/$NS_OLD/#gno.land/r/$ADDR/#g"
fi

# addpkg <dir>: simulate, then broadcast with gas used + 20 % and fee gas wanted / 1000 + 1 ugnot
addpkg() {
	local dir=$1 path sim used want
	path="$(sed -n 's/^module = "\(.*\)"/\1/p' "$dir/gnomod.toml")"
	sim="$(pass | "$GNOKEY" maketx addpkg -pkgpath "$path" -pkgdir "$dir" -gas-wanted 500000000 -gas-fee 500001ugnot \
		-simulate only -broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" -insecure-password-stdin "$KEY" 2>&1 || true)"
	used="$(sed -n 's/^GAS USED: *\([0-9]*\).*/\1/p' <<<"$sim" | head -1)"
	if [ -z "$used" ] || grep -q '^Data:' <<<"$sim"; then echo "simulation of $path failed:"; grep -v '^Enter password' <<<"$sim" | head -20; exit 1; fi
	want=$(( used * 12 / 10 ))
	{
		echo; echo "### addpkg $path ($(find "$dir" -name '*.gno' | wc -l) .gno files)"
		echo "\$ gnokey maketx addpkg -pkgpath $path -pkgdir <copy of $(basename "$dir")> -gas-wanted $want -gas-fee $(( want / 1000 + 1 ))ugnot -broadcast -chainid $CHAINID  # signer: $KEY $ADDR"
	} | tee -a "$OUT"
	pass | "$GNOKEY" maketx addpkg -pkgpath "$path" -pkgdir "$dir" -gas-wanted "$want" -gas-fee "$(( want / 1000 + 1 ))ugnot" \
		-broadcast -chainid "$CHAINID" -remote "$REMOTE" -home "$KEYHOME" -insecure-password-stdin "$KEY" 2>&1 |
		grep -v '^Enter password\|^EVENTS:\|^INFO: *$' | tee -a "$OUT"
}

echo "# Deploying Stampback on $NET ($CHAINID) as $KEY ($ADDR), $(date -u '+%Y-%m-%d %H:%M UTC')" | tee "$OUT"
addpkg "$WORK/v1"
addpkg "$WORK/shop"
echo
echo "realm: $(sed -n 's/^module = "gno.land\(.*\)"/\1/p' "$WORK/v1/gnomod.toml")   shop: $(sed -n 's/^module = "gno.land\(.*\)"/\1/p' "$WORK/shop/gnomod.toml")"
[ "$NET" = onyx ] && echo "on onyx-1 a new package waits for the package approvals oracle (about 30 s) before it can be called"
echo "transcript: $OUT"
