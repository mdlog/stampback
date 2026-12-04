#!/usr/bin/env bash
# Run Stampback's main flow against a node and record every receipt.
#
#   scripts/stage.sh local   # gnodev on 127.0.0.1:26657 (chain id "dev")
#   scripts/stage.sh onyx    # onyx-1
#
# Each call is simulated first and sized from the simulation (see lib.sh).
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
OUT="${OUT:-$ROOT/evidence/transcripts/stage-$NET.txt}"
# shellcheck source=lib.sh
. "$ROOT/scripts/lib.sh"
SENDER="${SENDER:-alice}"; ADDRESSEE="${ADDRESSEE:-bob}"; INTRUDER="${INTRUDER:-mallory}"

S="$(addr "$SENDER")"; A="$(addr "$ADDRESSEE")"; I="$(addr "$INTRUDER")"
{
	echo "# Stampback on $NET ($CHAINID), $(date -u '+%Y-%m-%d %H:%M UTC')"
	echo "sender $SENDER = $S"; echo "addressee $ADDRESSEE = $A"; echo "intruder $INTRUDER = $I"
} | tee "$OUT"

call "1. $SENDER posts a postcard to $ADDRESSEE" "$SENDER" "$SB" Post "$A" "Saved you a seat by the fire. Bring the dice." 72
ID="$(last_id)"
call "2. $INTRUDER tries to pick it up (refused)" "$INTRUDER" "$SB" PickUp "$ID"
call "3. $ADDRESSEE picks it up (the refund goes to $ADDRESSEE)" "$ADDRESSEE" "$SB" PickUp "$ID"
call "4. $SENDER posts one that expires in an hour (to reclaim later)" "$SENDER" "$SB" Post "$A" "If you don't come for this one, I'll take it back." 1
call "5. $ADDRESSEE orders from the example shop, which leaves a postcard through Notify" "$ADDRESSEE" "$SHOP" Order "a tavern mug"
echo; echo "transcript: $OUT"
