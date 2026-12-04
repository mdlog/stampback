#!/usr/bin/env bash
# Checks the finished take, then writes out/contact.png (a frame every 5 s): look at it before calling it done.
#
#   bash video/verify.sh
set -uo pipefail

V="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT="$V/out"
MP4="$OUT/stampback-demo.mp4"
FF="$HOME/.local/bin/ffmpeg"; FP="$HOME/.local/bin/ffprobe"
fails=0
check() { if eval "$2"; then echo "ok    $1"; else echo "FAIL  $1"; fails=$((fails + 1)); fi; }

[ -f "$MP4" ] || { echo "no $MP4"; exit 1; }
dur=$("$FP" -v error -show_entries format=duration -of csv=p=0 "$MP4")
vid=$("$FP" -v error -select_streams v:0 -show_entries stream=codec_name,width,height,r_frame_rate -of csv=p=0 "$MP4")
aud=$("$FP" -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate -of csv=p=0 "$MP4")
check "length $dur s is at most 180 s" "awk -v d=$dur 'BEGIN{exit !(d <= 180)}'"
check "video is h264 1920x1080 30 fps ($vid)" "[ '$vid' = 'h264,1920,1080,30/1' ]"
check "audio is AAC 48 kHz ($aud)" "[ '$aud' = 'aac,48000' ]"

# Words the project never uses about itself (TRACK.md W1/W3), in the narration and in everything shown on screen.
BANNED='read receipt|anti-spam|antispam|private|cannot lose|pays the reader|guaranteed'
check "no banned wording in the narration" "! jq -r '.[].narration' '$OUT/beats.json' | grep -Eiq '$BANNED'"
check "no banned wording on screen" "! jq -r '.[].seen[].text' '$OUT/timeline.json' | grep -Eiq '$BANNED'"
check "no e-mail address on screen" "! jq -r '.[].seen[].text' '$OUT/timeline.json' | grep -Eq '[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+\\.[a-z]{2,}'"
check "no gnoweb error page was filmed" "! jq -r '.[].seen[].text' '$OUT/timeline.json' | grep -Eq '500 Internal|Bad Request|panic:'"

# Every live beat left a receipt with a hash; the refusals were refused for the reason the narration gives.
for b in post stranger relay pickup notify; do
	check "receipt for $b" "[ \"\$(jq -r '.$b.hash // empty' '$OUT/receipts.json')\" != '' ]"
done
check "the stranger was refused by the inbox key" "jq -r '.stranger.error' '$OUT/receipts.json' | grep -q 'is waiting for you'"
check "the relay was refused as not direct" "jq -r '.relay.error' '$OUT/receipts.json' | grep -q 'must be called directly by an account'"
check "the pickup's total cost was negative" "[ \"\$(jq -r '.pickup.total' '$OUT/receipts.json')\" -lt 0 ]"
check "the pickup refunded what the post locked, within 1 %" "jq -e '.post.fee as \$f | ((.pickup.refund - \$f) | fabs) <= (\$f / 100)' '$OUT/receipts.json' >/dev/null"

# A frame every 5 s, tiled, to look at.
"$FF" -v error -y -i "$MP4" -vf "fps=1/5,scale=480:-1,tile=6x6:padding=6:color=0x0b0e13" -frames:v 1 "$OUT/contact.png" && echo "wrote $OUT/contact.png"
[ "$fails" -eq 0 ] && echo "all checks passed" || { echo "$fails check(s) failed"; exit 1; }
