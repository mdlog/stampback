#!/usr/bin/env bash
# Leave postcards for visitors to find, in one command.
#
#   scripts/seed.sh local|onyx
#
# - KEEP postcards from SENDER to ADDRESSEE that live 720 hours (30 days), so
#   the inbox and "all" pages show real postcards for a month.
# - SWEEPABLE postcards from SENDER to STRAY, an address that will never sign,
#   that live one hour. 25 hours after this runs, any funded account can call
#   Sweep on them and collect the stamp: the one action a visitor with a
#   single account can take that pays them.
#
# At most 8 postcards from one sender can wait in one inbox, so run it again
# after the old ones are gone, or with another SENDER.
#
# Environment: KEYHOME (required), SENDER (default alice), ADDRESSEE (default
# bob), STRAY (an address, default: key "fresh"), KEEP (default 2), SWEEPABLE
# (default 8), PASSFILE, OUT (default evidence/transcripts/seed-<net>.txt).
set -euo pipefail

NET="${1:?usage: seed.sh local|onyx}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/evidence/transcripts/seed-$NET.txt}"
# shellcheck source=lib.sh
. "$ROOT/scripts/lib.sh"
SENDER="${SENDER:-alice}"; ADDRESSEE="${ADDRESSEE:-bob}"
KEEP="${KEEP:-2}"; SWEEPABLE="${SWEEPABLE:-8}"
A="$(addr "$ADDRESSEE")"
STRAY="${STRAY:-$(addr fresh)}"
[ -n "$STRAY" ] || { echo "set STRAY to an address that will never sign" >&2; exit 2; }

{
	echo "# Seeding Stampback on $NET ($CHAINID), $(date -u '+%Y-%m-%d %H:%M UTC')"
	echo "sender $SENDER = $(addr "$SENDER"); addressee $ADDRESSEE = $A; stray = $STRAY"
} | tee -a "$OUT"

keep_text=(
	"The tavern keeps a room for travellers. This card will wait here for a month."
	"Third table from the hearth, every Thursday. Pick this up and the stamp is yours."
	"A postcard costs its sender about 0.23 GNOT. Picking it up pays that back to you."
	"Postcards are public: anyone can read this one. Only its addressee can collect it."
)
for i in $(seq 1 "$KEEP"); do
	call "keep $i: $SENDER to $ADDRESSEE, 720 h" "$SENDER" "$SB" Post "$A" "${keep_text[$(( (i - 1) % ${#keep_text[@]} ))]}" 720
done
for i in $(seq 1 "$SWEEPABLE"); do
	call "sweepable $i: $SENDER to stray, 1 h" "$SENDER" "$SB" Post "$STRAY" "Nobody is coming for this one. A day after it expires, whoever sweeps it collects the stamp. ($i)" 1
done
# When each stray postcard opens to Sweep: its own expiry (from the Posted event) plus the 24 h grace.
{
	echo; echo "### sweepable from (expires + 24 h, from each Posted event)"
	grep -o '"id","value":"[0-9]*"},{"key":"to","value":"'"$STRAY"'"}.*"expires","value":"[0-9]*"' "$OUT" |
		sed 's/.*"id","value":"\([0-9]*\)".*"expires","value":"\([0-9]*\)"/\1 \2/' | sort -un |
		while read -r id exp; do echo "#$id  $(date -u -d "@$((exp + 86400))" '+%Y-%m-%d %H:%M:%S UTC')"; done
} | tee -a "$OUT"
echo; echo "transcript: $OUT"
