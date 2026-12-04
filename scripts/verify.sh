#!/usr/bin/env bash
# Run every check this repository relies on and keep the transcripts.
#
#   scripts/verify.sh          # writes evidence/transcripts/verify-<version>.txt
#
# Needs the toolchain from scripts/bootstrap.sh (and `scripts/bootstrap.sh v1.8.1`
# for the second pass). Each step's command is printed before its output.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
OUT="$ROOT/evidence/transcripts"
mkdir -p "$OUT"

run() { echo; echo "\$ $*"; "$@" 2>&1; echo "[exit $?]"; }

for bin in "$ROOT/.tools/bin" "$ROOT/.tools/v1.8.1/bin"; do
	[ -x "$bin/gno" ] || continue
	ver="$("$bin/gno" version | awk '{print $3}')"
	{
		echo "# verify.sh with gno $ver, $(date -u '+%Y-%m-%d %H:%M UTC')"
		run "$bin/gno" fmt -l ./realm ./example ./evidence/refund-error ./evidence/onyx/thief
		echo "(gno fmt -l lists files that are not formatted; none above means all are)"
		run "$bin/gno" lint ./...
		run "$bin/gno" test -v ./...
		run "$bin/gno" test -v ./evidence/onyx/thief
	} > "$OUT/verify-$ver.txt"
	grep -E '^\$|^\[exit|^ok|^FAIL|^--- FAIL' "$OUT/verify-$ver.txt"
done

# Manual unbounded-iteration check: every loop and tree walk in non-test realm
# code, for a person to read against its bound (see README, "Bounded work").
{
	echo "# Every loop and tree walk in non-test code"
	grep -n -E '^[[:space:]]*for\b|\.Iterate(ByOffset)?\(' realm/*.gno example/shop/*.gno | grep -v '_test.gno:'
} > "$OUT/loops.txt"
cat "$OUT/loops.txt"
