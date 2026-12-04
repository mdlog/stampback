# The demo video

A narrated 1080p MP4 made by a pipeline, with no screen recorder and no human voice, so it can be shot again whenever
the chain or the realm's pages change. The narration is the clock: every on-screen action is tied to a phrase in the
voice's word timings, and every clip lasts at least as long as its narration.

What is on screen is real:

- **gnoweb pages** are the live onyx-1 pages, filmed in headless Chrome at 1.25 zoom. The labels, highlights and
  terminal overlay are drawn by the recorder on top of the page; nothing on the page is changed.
- **Terminal shots** are the output of real `gnokey maketx call` transactions, run on onyx-1 just before the beat is
  filmed (`prepare` in `beats.mjs`). The command shown is the command that ran, with three shell variables left
  unexpanded: `R` (the realm path), `NET` (`-chainid onyx-1 -remote <rpc>`) and `PW` (the keybase password file, read
  on stdin; it is never shown). A beat refuses to be filmed when the chain answers differently from what its
  narration says: a stamp that is not the narrated GNOT figure, a refusal for another reason, a pickup whose total cost
  is not negative.
- **Recorded shots** (the hook's receipt 5, the relay refused for the addressee, the reclaim) are labelled
  `recorded` with their receipt number and block, and read from `evidence/onyx/`.
- **Every number spoken** comes from `out/take.json`, which `select.mjs` builds from the goldens
  (`scripts/tabulate.py`), the verify transcripts, the audit report, the receipts and onyx-1 itself.

The transactions a take sends are listed in `out/receipts.json` and added to `evidence/onyx/RECEIPTS.md`.

## Run it

Needs the keys `deployer`, `reader` and `intruder` in `../.keys` (or `KEYHOME`), the keybase password in
`../.secrets/keybase-password` (or `PW`), Google Chrome, Node 22, `~/.local/bin/ffmpeg`, and
`python3 -m venv video/.venv && video/.venv/bin/pip install edge-tts`.

```sh
npm --prefix video install          # playwright-core only; it drives the system Chrome
node video/select.mjs               # out/take.json: every number the narration says; refuses if a live shot cannot be filmed
node video/beats.mjs                # out/beats.json: the narration, written and spoken
video/.venv/bin/python video/tts.py # out/tts/: one MP3 and word timings per beat; prints the projected length
node video/record.mjs --probe       # every page and selector resolves; sends nothing
node video/record.mjs               # films every beat (sends the live transactions); or name beats to refilm them
video/.venv/bin/python video/build.py   # captions, then out/stampback-demo.mp4 and out/youtube.md
bash video/verify.sh                # format, length, wording, receipts; writes out/contact.png
```

Refilming `post` means refilming `stranger`, `relay` and `pickup` after it: they act on the postcard it sends.

## Files

| file | does |
|---|---|
| `config.mjs` | paths, endpoints, the cast (which key plays sender, addressee, stranger) |
| `select.mjs` | builds `take.json` and checks balances, inbox room and the stamp by simulation |
| `beats.mjs` | the beats: narration, page or overlay, source label, actions tied to phrases, live transactions |
| `tx.mjs` | `gnokey` calls (shown as run), receipt parsing, queries |
| `scenes.mjs` | the filming layer: labels, lower thirds, highlights, the terminal stage, title and table cards |
| `run.mjs` | runs a shell command and captures it for a terminal shot |
| `tts.py` | edge-tts narration (`en-US-AndrewNeural`) with word timings |
| `record.mjs` | films each beat from a Chrome screencast; `--probe` checks without filming or sending |
| `captions.py` | burned-in captions and the `.srt`, punctuated from the written narration |
| `build.py` | cuts the clips to their narration, adds voice and captions, writes the MP4 and `youtube.md` |
| `verify.sh` | the checks a finished take must pass, and the contact sheet |
| `script-md.mjs` | writes `out/VIDEO_SCRIPT.md`: each beat's time in the cut, its labels, its transaction, its narration |
| `receipts-md.mjs` | prints (or with `--write` inserts) the RECEIPTS.md rows for the transactions a take sent |

`out/` (clips, audio, the MP4) is not committed.
