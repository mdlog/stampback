#!/usr/bin/env bash
# Build the pinned Gno toolchain into ./.tools so every transcript in this
# repository can be reproduced byte for byte.
#
#   scripts/bootstrap.sh            # v1.8.0 (the pin) into .tools/bin
#   scripts/bootstrap.sh v1.8.1     # also build v1.8.1 (what onyx-1 runs) into .tools/v1.8.1/bin
#
# v1.8.0 and v1.8.1 share the same VM semantics; the golden filetests in this
# repository pass unchanged under both (see evidence/).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PIN="v1.8.0"
PIN_COMMIT="fc79041f4cd1a7b3ed4b316dc5ac14162eb78730"
EXTRA="${1:-}"

build() {
	local tag="$1" src="$2" bin="$3"
	if [ ! -d "$src/.git" ]; then
		git clone --quiet --filter=blob:none https://github.com/gnolang/gno.git "$src"
	fi
	git -C "$src" fetch --quiet --tags origin
	git -C "$src" -c advice.detachedHead=false checkout --quiet "$tag"
	mkdir -p "$bin"
	(cd "$src" && GOBIN="$bin" make install >/dev/null)
	"$bin/gno" version
}

build "$PIN" "$ROOT/.upstream/gno" "$ROOT/.tools/bin"
got="$(git -C "$ROOT/.upstream/gno" rev-parse HEAD)"
if [ "$got" != "$PIN_COMMIT" ]; then
	echo "pinned tag $PIN resolved to $got, expected $PIN_COMMIT" >&2
	exit 1
fi

if [ -n "$EXTRA" ]; then
	if [ ! -d "$ROOT/.upstream/gno-$EXTRA" ]; then
		git -C "$ROOT/.upstream/gno" worktree add --quiet --detach "../gno-$EXTRA" "$EXTRA"
	fi
	mkdir -p "$ROOT/.tools/$EXTRA/bin"
	(cd "$ROOT/.upstream/gno-$EXTRA" && GOBIN="$ROOT/.tools/$EXTRA/bin" make install >/dev/null)
	"$ROOT/.tools/$EXTRA/bin/gno" version
fi

echo "toolchain ready: export PATH=\"$ROOT/.tools/bin:\$PATH\""
