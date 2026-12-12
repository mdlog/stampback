#!/usr/bin/env bash
# Read every deployed .gno file back from the chain and compare it, byte for
# byte, with this repository at a given commit (default: the tag
# deployed-onyx-1, the commit that was deployed) and with the working tree.
#
#   scripts/source-match.sh [commit]
#   REMOTE=https://rpc.gno.land:443 scripts/source-match.sh deployed-gnoland-1   # mainnet (no thief fixture there)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
GNOKEY="${GNOKEY:-.tools/bin/gnokey}"
REMOTE="${REMOTE:-https://rpc.onyx.testnets.gno.land:443}"
REF="${1:-deployed-onyx-1}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# qfile <path>: the query's data, without gnokey's "height:" line, "data: "
# prefix and trailing newline
qfile() {
	"$GNOKEY" query vm/qfile -data "$1" -remote "$REMOTE" |
		sed '1{/^height: /d}' | sed '1s/^data: //' | head -c -1
}

echo "# Deployed source against this repository, $(date -u '+%Y-%m-%d %H:%M UTC')"
echo "# chain: $REMOTE    commit: $REF = $(git rev-parse --short "$REF^{commit}")    working tree: $(git rev-parse --short HEAD)$(git diff --quiet || echo '+changes')"
PAIRS=(
	"gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1:realm"
	"gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/shop:example/shop"
)
case "$REMOTE" in *onyx*) PAIRS+=("gno.land/r/g12mw6eqp268ez744vvj4cx4dp7pevflsnnvlgyk/thief:evidence/onyx/thief") ;; esac
for pair in "${PAIRS[@]}"; do
	pkg="${pair%%:*}"; dir="${pair#*:}"
	echo; echo "## $pkg ($dir/)"
	echo "| file | = $REF | = working tree |"
	echo "|---|---|---|"
	for f in $(qfile "$pkg"); do
		case "$f" in *.gno) ;; *) continue ;; esac
		local_path="$dir/$f"; [ -f "$local_path" ] || local_path="$dir/filetests/$f"
		qfile "$pkg/$f" > "$TMP/chain"
		at_ref=no; git show "$REF:$local_path" 2>/dev/null | cmp -s - "$TMP/chain" && at_ref=yes
		now=no; cmp -s "$local_path" "$TMP/chain" && now=yes
		echo "| $f | $at_ref | $now |"
	done
done
