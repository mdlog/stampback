#!/usr/bin/env bash
# Leave sweepable postcards that open one after another across a window, so a
# visitor who arrives at any point in it finds postcards to sweep.
#
#   scripts/seed-window.sh local|onyx "FIRST" STEP_HOURS COUNT
#
#   FIRST       when the first postcard may be swept, e.g. "2026-12-17 04:00 UTC"
#   STEP_HOURS  hours between two openings
#   COUNT       how many postcards
#
# A postcard can be swept GraceHours (24) after it expires, so each one is left
# with a lifetime of (its opening - 24 h - now), rounded to whole hours.
# Postcards go to the addresses in STRAYS (space-separated; default: the two
# made by scripts/stray-address.py from the phrases below), taking turns, from
# the keys in SENDERS (default "deployer reader intruder"). One sender may have
# at most 8 postcards waiting in one inbox, so COUNT can be at most
# 8 x senders x strays.
#
# Environment: KEYHOME (required), PASSFILE, SENDERS, STRAYS,
# OUT (default evidence/transcripts/seed-window-<net>.txt).
set -euo pipefail

NET="${1:?usage: seed-window.sh local|onyx FIRST STEP_HOURS COUNT}"
FIRST="${2:?FIRST}"; STEP="${3:?STEP_HOURS}"; COUNT="${4:?COUNT}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/evidence/transcripts/seed-window-$NET.txt}"
# shellcheck source=lib.sh
. "$ROOT/scripts/lib.sh"

PHRASE_A="stampback: sweepable postcards for Gnome Tavern judging, inbox A"
PHRASE_B="stampback: sweepable postcards for Gnome Tavern judging, inbox B"
read -r -a senders <<<"${SENDERS:-deployer reader intruder}"
read -r -a strays <<<"${STRAYS:-$("$ROOT/scripts/stray-address.py" "$PHRASE_A") $("$ROOT/scripts/stray-address.py" "$PHRASE_B")}"
(( COUNT <= 8 * ${#senders[@]} * ${#strays[@]} )) || { echo "COUNT is over 8 x senders x strays" >&2; exit 2; }
first=$(date -u -d "$FIRST" +%s)

{
	echo "# Postcards that open to Sweep from $(date -u -d "@$first" '+%Y-%m-%d %H:%M UTC'), one every $STEP h, $COUNT in all"
	echo "# on $NET ($CHAINID), left $(date -u '+%Y-%m-%d %H:%M UTC')"
	echo "senders: ${senders[*]}"
	echo "strays:  ${strays[*]}"
	if [ -z "${STRAYS:-}" ]; then
		echo "         (scripts/stray-address.py \"$PHRASE_A\""
		echo "          and \"$PHRASE_B\": nobody holds a key for either)"
	fi
} | tee -a "$OUT"

for i in $(seq 0 $(( COUNT - 1 ))); do
	to="${strays[$(( i % ${#strays[@]} ))]}"
	who="${senders[$(( (i / ${#strays[@]}) % ${#senders[@]} ))]}"
	target=$(( first + i * STEP * 3600 ))
	now=$(date -u +%s)
	ttl=$(( (target - 86400 - now + 3599) / 3600 )) # rounded up: never opens before its target
	# The text names a time no earlier than the real opening: the block lands a
	# few seconds after `now`, so allow 2 minutes and round up to 5 minutes.
	opens=$(( (now + 120 + ttl * 3600 + 86400 + 299) / 300 * 300 ))
	text="Left for whoever passes by during the Gnome Tavern judging. From $(date -u -d "@$opens" '+%b %-d, %H:%M UTC') anyone may sweep it and keep the stamp. ($(( i + 1 ))/$COUNT)"
	call "window $(( i + 1 ))/$COUNT: $who to $to, $ttl h" "$who" "$SB" Post "$to" "$text" "$ttl"
done

# When each postcard opens to Sweep: its own expiry (from the Posted event) plus the 24 h grace.
{
	echo; echo "### sweepable from (expires + 24 h, from each Posted event)"
	for to in "${strays[@]}"; do
		grep -o '"id","value":"[0-9]*"},{"key":"to","value":"'"$to"'"}.*"expires","value":"[0-9]*"' "$OUT" |
			sed 's/.*"id","value":"\([0-9]*\)".*"expires","value":"\([0-9]*\)"/\1 \2/' |
			while read -r id exp; do echo "#$id  $(date -u -d "@$((exp + 86400))" '+%Y-%m-%d %H:%M:%S UTC')  $to"; done
	done | sort -k2,3
} | tee -a "$OUT"
echo; echo "transcript: $OUT"
