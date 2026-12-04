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

for bin in .tools/bin .tools/v1.8.1/bin; do # relative, so transcripts carry no local paths
	[ -x "$bin/gno" ] || continue
	ver="$("$bin/gno" version | awk '{print $3}')"
	{
		echo "# verify.sh with gno $ver, $(date -u '+%Y-%m-%d %H:%M UTC')"
		# gno fmt does not descend into filetests/, so those folders are named too.
		run "$bin/gno" fmt -diff ./realm ./realm/filetests ./example/shop ./example/shop/filetests \
			./evidence/refund-error ./evidence/refund-error/filetests ./evidence/onyx/thief
		echo "(gno fmt -diff prints every change it would make and exits 1 if there is one)"
		run "$bin/gno" lint ./...
		run "$bin/gno" test -v ./...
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
