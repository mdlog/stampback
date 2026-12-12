<div align="center">

<img src=".github/assets/logo.svg" alt="Stampback logo" width="120" height="120">

# Stampback

**Postcards on gno.land whose stamp the addressee collects.**

One Gno realm, live on Gno.land mainnet (gnoland-1) and the onyx-1 testnet, rendered by gnoweb. The storage deposit a postcard locks from its sender
is refunded to whoever deletes it, and until it expires only the addressee may.

[![live on: gnoland-1 mainnet](https://img.shields.io/badge/live%20on-gnoland--1%20mainnet-2ea44f?style=flat-square)](https://gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1)
[![live on: onyx-1 testnet](https://img.shields.io/badge/live%20on-onyx--1%20testnet-2ea44f?style=flat-square)](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1)
[![gno: v1.8.0 | v1.8.1](https://img.shields.io/badge/gno-v1.8.0%20%7C%20v1.8.1-242938?style=flat-square)](#testing)
[![CI](https://github.com/mdlog/stampback/actions/workflows/test.yml/badge.svg)](https://github.com/mdlog/stampback/actions/workflows/test.yml)
[![tests: 14 unit · 131 golden](https://img.shields.io/badge/tests-14%20unit%20%C2%B7%20131%20golden-2ea44f?style=flat-square)](#testing)
[![demo: video 2:47](https://img.shields.io/badge/demo-video%202%3A47-FF0000?style=flat-square&logo=youtube&logoColor=white)](https://youtu.be/wjMunpGj8e8)

[**Post office**](https://mdlog.github.io/stampback/) · [**Mainnet realm**](https://gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1) · [**Testnet realm**](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1) · [**Demo video**](https://youtu.be/wjMunpGj8e8) · [**Receipts**](evidence/onyx/RECEIPTS.md) · [**Try it**](#collect-a-stamp-in-two-minutes) · [**Security model**](#security-model)

</div>

## Contents

- [Collect a stamp in two minutes](#collect-a-stamp-in-two-minutes)
- [Overview](#overview)
- [Key numbers](#key-numbers)
- [How it works](#how-it-works)
- [Quick start](#quick-start)
- [API reference](#api-reference)
- [Security model](#security-model)
- [Storage design](#storage-design)
- [Testing](#testing)
- [Deployment](#deployment)
- [Limitations](#limitations)
- [Notes on the sources](#notes-on-the-sources)
- [Project structure](#project-structure)
- [Roadmap](#roadmap)
- [License](#license)

## Collect a stamp in two minutes

Open the [post office page](https://mdlog.github.io/stampback/). It reads the realm live from onyx-1 and shows a postcard
you can sweep now. With [Adena](https://adena.app) on onyx-1, press **Sweep with Adena**; without it, copy the gnokey
command shown under the postcard. Three sweeps have settled on onyx-1 so far (receipts 19 to 21, the last one signed in
Adena from that page): each refunded about 225,000 ugnot against a fee of about 9,700 ugnot. The same steps by hand:

1. Get an onyx-1 account: the [agent faucet](https://faucet-agent.onyx.testnets.gno.land/limits) grants 50 GNOT a day.
2. Pick a postcard that is open. 48 postcards (#17 to #64) were left for two inboxes nobody holds a key for, and one of
   them opens to `Sweep` every two hours from 2026-12-17 00:30 to 2026-12-20 22:33 UTC
   ([open times](evidence/onyx/13-judge-window.txt), receipt 18). The inbox pages mark the open ones "expired: anyone
   can sweep it": [inbox A](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1:to/g1jjwhexwt79wn82xnm3clerzcqk499u8heycrp6), [inbox B](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1:to/g1c5wm2a7ku7w4pazkerg2v9xvpxx2gjf6v79342), and [the first seed's inbox](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1:to/g19g2dk0egr8rnaf82ctljlnplx7qf52spy70wkg).
3. Sweep it:

   ```sh
   gnokey maketx call -pkgpath gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1 \
     -func Sweep -args <inbox address> -args <id> -gas-wanted 12000000 -gas-fee 12001ugnot \
     -broadcast -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <your key>
   ```

   The output shows `STORAGE REFUND` of about 229,000 ugnot and a negative `TOTAL TX COST`: the chain paid you to delete
   the postcard.

Use this fee rather than the `Sweep` link on the realm's pages: that link opens gnoweb's help page, whose ready-made
command sets a 1 GNOT fee, more than the stamp. Nobody can pick these postcards up, because nobody holds a key for the two
inboxes: each address is the first 20 bytes of the SHA-256 of a published phrase, which anyone can recompute with
`scripts/stray-address.py "stampback: sweepable postcards for Gnome Tavern judging, inbox A"` (or `inbox B`).

## Overview

Leaving a postcard stores it in a realm, so the chain locks a storage deposit from the sender. Picking it up deletes it, and the chain refunds the deposit for the freed bytes to whoever signs the deletion. Stampback lets only the addressee sign that deletion until the postcard expires. A sender ends up paying only for postcards that were collected: a stamp nobody collects goes back to the sender, or, a day after that window, to whoever sweeps it.

The realm never touches coins: it imports no banker. Every payment here is the chain's own storage-deposit accounting.

| | |
|---|---|
| Realm | `gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1`, the same path on [gnoland-1 mainnet](https://gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1) and on [onyx-1](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1) |
| Example integration | [`…/stampback/shop`](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/shop), a realm that leaves each buyer a postcard through `Notify` (on onyx-1; on gnoland-1 it is deployed and waiting in the package review queue) |
| Post office page | [mdlog.github.io/stampback](https://mdlog.github.io/stampback/): live postcards and ready-to-copy commands; it reads the chain and signs nothing (source in `docs/`) |
| Demo video | [youtu.be/wjMunpGj8e8](https://youtu.be/wjMunpGj8e8) (2:47): live onyx-1 transactions, each labelled with its receipt |
| Receipts | [`evidence/onyx/RECEIPTS.md`](evidence/onyx/RECEIPTS.md): deployment, calls, and refused attacks, each with its hash |
| Toolchain | gno v1.8.0 (`fc79041f4`); every test also passes unchanged on v1.8.1, the code onyx-1 runs (it reports `vm.version=v1.8.1-rc.1`, a tag on the same commit as `v1.8.1`) |

## Key numbers

All from golden filetests that `gno test` checks, or from onyx-1 receipts.

| | measured |
|---|---|
| What one postcard locks from its sender | 2,171 bytes (1-byte text) to 2,454 bytes (280-byte text) on onyx-1: **≈ 0.22 to 0.25 GNOT** at 100 ugnot per byte ([simulations](evidence/onyx/12-simulations.txt)); the ten seeded posts locked 2,225 to 2,279 bytes ([seed](evidence/onyx/08-seed.txt)). The first postcard in an empty realm locks about 1,200 bytes (receipts 3 and 6) |
| What the addressee's pickup refunds, against what posting it locked | within 10 to 21 bytes at 1, 16, 256 and 1,024 stored postcards; over 48 pickups in random order, 44 within ±16 bytes, largest error 1,011 bytes ([why](#refund-error)) |
| A pickup on onyx-1 | **total tx cost −110,240 ugnot**: 116,900 refunded, 6,660 fee ([receipt 5](evidence/onyx/RECEIPTS.md)) |
| A pickup on a local node, mid-sized tree | total tx cost −209,782 ugnot: 217,600 refunded for 2,176 bytes, 7,818 fee ([transcript](evidence/transcripts/stage-local.txt)) |
| A stranger's pickup on onyx-1 | refused: `no postcard #1 is waiting for you` ([receipt 4](evidence/onyx/RECEIPTS.md)) |
| A pickup relayed through another realm on onyx-1, even signed by the addressee | refused: `must be called directly by an account` ([receipts 9, 10](evidence/onyx/RECEIPTS.md)) |
| What the realm keeps after every postcard is gone | 31 to 57 bytes (the id counter and four totals) |
| Gas per call | `Post`: 5.4 M into an empty realm on onyx-1 (receipt 3), then about 362 k more for every postcard already waiting in that inbox, up to 28.6 M for the 64th ([curve](evidence/transcripts/gas-full-inbox.txt), measured on local gnodev, whose first post came within 0.02 % of receipt 3). `PickUp`: 5.5 to 7.6 M on onyx-1, 8.6 M from a full inbox. `shop.Order`: 7.0 M. At 1 ugnot per 1,000 gas the fee is 0.005 to 0.029 GNOT |

## How it works

```mermaid
sequenceDiagram
    autonumber
    actor S as Sender
    participant R as Stampback realm
    participant C as gno.land storage deposit
    actor A as Addressee
    S->>R: Post(to, text, ttlHours)
    R->>C: stores the postcard (about 2.2 to 2.5 KB)
    C-->>S: locks ≈ 0.22 to 0.25 GNOT from the signer
    A->>R: PickUp(id), signed directly by the addressee
    R->>C: deletes the postcard
    C-->>A: refunds the freed bytes to the signer
```

A postcard leaves the realm in one of three ways, and whoever signs that transaction receives the refund:

```mermaid
stateDiagram-v2
    [*] --> Waiting: Post, or Notify from a realm
    Waiting --> Expired: ttlHours pass
    Expired --> Sweepable: 24 h later
    Waiting --> [*]: PickUp by the addressee
    Expired --> [*]: PickUp, or Reclaim by the sender
    Sweepable --> [*]: PickUp, Reclaim, or Sweep by anyone
```

A postcard left through `Notify` names the calling realm as its sender, so nobody can `Reclaim` it: it is picked up or
swept.

The chain decides who receives a refund: the signer of the transaction that frees the bytes (`processStorageDeposit` in `gno.land/pkg/sdk/vm/keeper.go`, refund = realm deposit × bytes freed ÷ realm storage). Stampback decides only who may free which postcard, and when.

Open the [realm on onyx-1](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1): the home page has a form to send a postcard and one to open any inbox. Each waiting postcard links to the transaction that picks it up, takes it back, or sweeps it, whichever is open at the time.

## Quick start

### Try it on onyx-1

On onyx-1 with gnokey (any funded key; the [agent faucet](https://faucet-agent.onyx.testnets.gno.land/limits) grants 50 GNOT a day):

```sh
R=gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1
NET="-chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443"

# send a postcard; prints its id. The output shows STORAGE DELTA and STORAGE FEE.
# 35 M gas covers a post into an inbox that already holds 63 (28.6 M); add -simulate only to see the figures first.
gnokey maketx call -pkgpath $R -func Post -args <addressee g1...> -args "See you at the tavern" -args 72 \
  -gas-wanted 35000000 -gas-fee 35001ugnot -broadcast $NET <your key>

# as the addressee: pick it up. The output shows STORAGE REFUND and a negative TOTAL TX COST.
gnokey maketx call -pkgpath $R -func PickUp -args <id> -gas-wanted 12000000 -gas-fee 12001ugnot -broadcast $NET <addressee key>
```

The `Pick up` and `Sweep` links on the realm's pages open gnoweb's help page, whose ready-made command sets `-gas-fee 1000000ugnot`: 1 GNOT, more than any stamp, so with it the total cost is positive. Use the fees above.

With only one account, sweep. Postcards nobody collected become sweepable by anyone 24 hours after they expire, and the sweeper gets the stamp. Postcards #6 to #13 were left for `g19g2dk0egr8rnaf82ctljlnplx7qf52spy70wkg`, an address whose key was made for this and never signs, and are sweepable from about 12:10 UTC on 2026-12-05 until someone sweeps them ([seed transcript](evidence/onyx/08-seed.txt)):

```sh
# the output shows STORAGE REFUND of about 225,000 ugnot and a negative TOTAL TX COST
gnokey maketx call -pkgpath $R -func Sweep -args g19g2dk0egr8rnaf82ctljlnplx7qf52spy70wkg -args 6 \
  -gas-wanted 12000000 -gas-fee 12001ugnot -broadcast $NET <your key>
```

The [list of waiting postcards](https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1:all) shows which are open, each with a `Sweep` link. `scripts/seed.sh onyx` leaves more.

### Run it locally

```sh
scripts/bootstrap.sh            # builds gno, gnokey and gnodev v1.8.0 into .tools/bin (add "v1.8.1" for a second set)
.tools/bin/gno test ./...       # unit tests and golden filetests, about 30 s
scripts/verify.sh               # fmt, lint and test on every installed toolchain; transcripts in evidence/transcripts/
.tools/bin/gnodev local -no-examples -remote gno.land=https://rpc.onyx.testnets.gno.land:443   # serves the realm on 127.0.0.1:8888
KEYHOME=<gnokey home with keys alice, bob, mallory> scripts/stage.sh local       # the main flow, with receipts
KEYHOME=<gnokey home> scripts/deploy.sh onyx <your key>   # your own copy of both realms under gno.land/r/<your address>/
scripts/gas-full-inbox.sh       # fills one inbox to 64 on a throwaway gnodev and records Post's gas at every size
KEYHOME=<gnokey home> scripts/seed-window.sh onyx "2026-12-17 00:00 UTC" 2 48   # postcards that open to Sweep one at a time
(cd docs && python3 -m http.server 8000)   # the post office page on 127.0.0.1:8000, reading onyx-1
```

`gno test` downloads `avl`, `sanitize` and the test helpers from the chain into gno's module cache, and gnodev then uses those copies; they match onyx-1's byte for byte. Run the tests once before gnodev. The `sanitize` in v1.8.0's `examples/` is an older revision, which is why the gnodev command skips `examples/`.

## API reference

| function | who may call it | when | what happens to the deposit |
|---|---|---|---|
| `Post(cur, to, text, ttlHours) uint64` | an account, directly | any time | the signer pays for the new bytes |
| `Notify(cur, to, text, ttlHours) uint64` | another realm's code | any time | the outer transaction's signer pays; the postcard names the calling realm |
| `PickUp(cur, id)` | the addressee, directly | until the postcard is gone | refunded to the addressee |
| `Reclaim(cur, to, id)` | the account that posted it, directly | from expiry on | refunded to the sender |
| `Sweep(cur, to, id)` | any account, directly | from expiry + 24 h on | refunded to whoever sweeps |
| `Get(to, id) (Postcard, bool)`, `Waiting(to) int`, `Totals()` | anyone | any time | read only; `Postcard` is a copy |

Limits: text 1 to 280 bytes of UTF-8, not only spaces; lifetime 1 to 720 hours; at most 64 postcards waiting in one inbox and at most 8 of them from one sender. You cannot post to yourself or to the realm's own address. Every postcard emits an event (`Posted`, `PickedUp`, `Reclaimed`, `Swept`), so its history stays in the transaction indexer after its bytes are gone.

### Integrating with `Notify`

```go
import stampback "gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1"

func Ship(cur realm, buyer address) {
	// ...
	stampback.Notify(cross(cur), buyer, "Your order shipped.", 72)
}
```

The postcard names your realm's package path as its sender. The chain charges new storage to the transaction's signer, so the account that called your realm pays the deposit; tell your users. [`example/shop`](example/shop/shop.gno) is a complete example, deployed on onyx-1.

## Security model

### Trust boundaries

What each export trusts, and how each of the five threat classes in `docs/resources/gno-security.md` is closed.

| export | identity it acts on | how that identity is obtained |
|---|---|---|
| `Post` | sender = signer = payer | `cur.Previous().Address()`, after `cur.IsCurrent()` and `cur.Previous().IsUserCall()` |
| `Notify` | sender = calling realm | `cur.Previous().PkgPath()`, after `cur.IsCurrent()`; refused if `cur.Previous().IsUser()` (accounts and `maketx run` scripts) |
| `PickUp` | the inbox is the caller's own | key = caller address + id, so a caller cannot name another inbox |
| `Reclaim` | caller must equal the stored sender | stored sender compared with the direct caller; postcards from `Notify` have none |
| `Sweep` | anyone | only time is checked |

- **Why direct calls only.** The chain refunds the signer, not the calling realm. If a realm could call `PickUp`, a relay realm would let the signer of the relayed transaction collect a stamp meant for someone else, and a postcard addressed to a realm's address could be collected by anyone who calls that realm. `IsUserCall()` refuses every caller that is not the signing account itself, including `maketx run` scripts. Receipts 9 and 10 show the refusal on onyx-1.
- **Class 1a/1b (cur disclosure).** No interface in the realm, and `cur` is never handed to code the realm does not own. The two helpers that read `cur.Previous()` take the realm value as a non-first argument and check `rlm.IsCurrent()` first, the pattern in `effective-gno.md`.
- **Class 2 (designation forgery).** No function takes a caller's address or path as a parameter. `to` is the only address argument, and it names an inbox, never an identity being acted for.
- **Class 3 and 4 (implementation substitution, closed-over authority).** No exported function takes an interface, a callback or a constructor argument. Nothing outside the realm can change its behaviour.
- **No `chain/runtime/unsafe`, no `chain/banker`.** Caller identity comes only from `cur`. Coins attached to a call are not read; see Limitations.
- **Render input.** The path and query are parsed strictly (`net/url`, fixed routes, bech32 validation, `strconv` for numbers). Anything else gets a "Not found" page that does not repeat the input. Postcard text goes out one line at a time through `sanitize.InlineText`, so links, images, headings, tables, raw HTML and gnoweb tags show as the characters typed. Realm paths go through `sanitize.InlineCode`. The tests post hostile text and check the page: `TestRenderEscapesPostcardText`, `TestRenderMalformedPaths`. The live checks are in [`evidence/onyx/04-gnoweb-checks.txt`](evidence/onyx/04-gnoweb-checks.txt).

### Contract review checklist

From the official checklist [`docs/resources/gno-ai-contract-review.md`](https://github.com/gnolang/gno/blob/v1.8.1/docs/resources/gno-ai-contract-review.md) (gnolang/gno v1.8.1), line by line:

| item | here |
|---|---|
| Authenticated mutators take `cur realm` and call `cur.IsCurrent()` | yes, in `accountCaller` and `realmCaller`, which every mutator calls first. In a crossing function `cur` is always current (AGENTS.md says so), so the check guards the helpers, which take the realm value as an ordinary argument. |
| No `chain/runtime/unsafe` beside `cur realm` | not imported |
| Payment-guarded functions use `IsUserCall()` | `Post`, `PickUp`, `Reclaim`, `Sweep` |
| No pointer to internal mutable state returned | `Get` returns a `Postcard` value |
| No `/p/` pointer with mutators returned | the `avl.Tree` is unexported and never returned |
| No exported `/p/` struct field that is such a pointer | none |
| No `func(...)` callback with a `/p/`-typed parameter | none (the only closures are passed to the realm's own tree) |
| Interface parameters guarded with canonical asserts | no interface parameters |
| No `realm` value stored | none |
| `/p/` fields with callback iterators unexported | `cards` is unexported |
| Sensitive types declared in `/r/` | everything lives in the realm |
| `Render` sanitizes paths, keys and values | yes, above |
| `GetCoin` over `GetCoins` | no balance reads |

The official audit-pattern harness (`misc/audit-pattern-harness`) runs all ten of its rules against `realm/` with zero hits, and its `gno test` step passes ([report](evidence/transcripts/audit-harness.md); records in [`audit/`](audit)). Its rules match text, so a clean run is a smoke test, not a proof.

## Storage design

One `avl.Tree`, one node per postcard. The key is `<to>/<id, 10 digits>`, so one inbox is one key range. The value is one string: `<kind>|<from>|<posted>|<expires>|<text>`. There is no index by sender or by expiry.

The layout was chosen by measurement before the realm was written ([`evidence/probes/`](evidence/probes/README.md)):

- **The idiomatic slice removal refunds nothing.** With `append(s[:i], s[i+1:]...)` the backing array keeps its length and its stale tail, so in a 16-note inbox drained one by one, the first 15 pickups freed zero bytes. Rebuilding an exact-size slice frees each note's bytes.
- **A B+ tree turns stamps into a lottery.** `bptree` allocates nodes of about 10 KB, so the post that opens a leaf pays about 1 GNOT and the pickup that empties it receives about 1 GNOT.
- **One AVL node per postcard keeps each stamp with its postcard.** Each pickup refunded its own postcard's charge within 50 bytes for 46 of 48 postcards.
- **A struct costs three times a string.** A note stored as a 5-field struct took 724 bytes, the same note as one packed string 223.
- **Every extra index multiplies the stamp.** With indexes by id and by sender, a postcard cost about 6,400 bytes instead of 2,250.

### Refund error

The refund for a pickup is the bytes it frees, which are not exactly the bytes its post added: tree rotations move a few nodes. [`evidence/refund-error/`](evidence/refund-error) replays 48 posts to 12 addressees and 48 pickups in random order, one filetest per prefix, so the difference between two consecutive storage goldens is one operation.

| | min | median | max |
|---|---:|---:|---:|
| charge of a post (bytes) | 1,257 | 2,263 | 2,282 |
| refund of a pickup (bytes) | 1,237 | 2,263 | 2,275 |
| refund − that postcard's own charge (bytes) | −1,011 | 0 | +998 |

44 of 48 within ±16 bytes, 46 within ±64. The two large errors are the tree's first and last postcard: a lone root node costs about 1,000 bytes less than a node with a parent, so the first postcard into an empty realm is cheap (onyx-1 receipt 3: 1,200 bytes) and whoever removes a postcard that later becomes the last one gets that much less back. Totals match: 107,639 bytes charged, 107,602 refunded, 37 left.

At scale ([`realm/filetests/z_scale_*`](realm/filetests)):

| postcards stored | bytes per stored postcard | next post: charge | its pickup: refund | difference | refund for the oldest postcard | left after draining all |
|---:|---:|---:|---:|---:|---:|---:|
| 1 | 1,257 | 2,248 | 2,238 | −10 | 2,238 | 31 |
| 16 | 2,196 | 2,263 | 2,245 | −18 | 2,238 | 49 |
| 256 | 2,271 | 2,281 | 2,263 | −18 | 2,262 | 49 |
| 1,024 | 2,285 | 2,295 | 2,274 | −21 | 2,259 | 57 |

The drain step empties the realm through all three ways out (from 16 postcards up: half picked up, a quarter reclaimed, a quarter swept). `scripts/tabulate.py` prints both tables from the goldens.

### Bounded work

Every loop or tree walk in non-test code ([`evidence/transcripts/loops.txt`](evidence/transcripts/loops.txt)):

| where | walks | bound |
|---|---|---|
| `countInbox` (in `Post` and `Notify`) | one inbox's key range | stops at 64, and no inbox can hold more |
| `renderInbox` | one inbox's key range | 64 |
| `renderAll` | `IterateByOffset` | 50 per page |
| `quoteText` | lines of one postcard | 280 bytes of text |

There are no maps, so no map iteration. `countInbox` is the walk a caller pays for per entry. On a node every postcard it visits is read from the store, so `Post` costs about 362 k more gas for each postcard already waiting in that inbox: 5.4 M into an empty inbox, 28.6 M for the 64th, and a 65th is refused after 25.4 M, paid by whoever tried ([curve](evidence/transcripts/gas-full-inbox.txt), `scripts/gas-full-inbox.sh`). On onyx-1 the eight posts into the stray inbox went from 6.8 M to 9.2 M, the same slope ([seed](evidence/onyx/08-seed.txt)). The sender test is one string comparison, not a parse, to keep each visit cheap.

## Testing

[CI](.github/workflows/test.yml) runs `gno fmt`, `gno lint` and `gno test` with v1.8.0 and v1.8.1 on every push. `gno test ./...` runs 14 unit tests and 131 golden filetests: 32 for the realm, 97 random-order refund steps, one for the shop and one for the attacker realm. The 1,081 layout-probe filetests in `evidence/probes/` are separate workspaces and run from their own folders. The same goldens pass on v1.8.0 and v1.8.1: [`verify-v1.8.0.txt`](evidence/transcripts/verify-v1.8.0.txt), [`verify-v1.8.1.txt`](evidence/transcripts/verify-v1.8.1.txt).

- **Callers** (`TestCallsThroughRealmsAndScriptsAreRejected`, `z03`–`z05`, `z12`): a stranger, a wrapper realm, a `maketx run` script signed by the addressee or the sender, and an account calling `Notify` are all refused. Built with `testing.NewUserRealm`, `testing.NewCodeRealm` and `runtime.NewRealm(addr, "gno.land/e/<addr>/run")`.
- **Origin caller and attached coins** (`TestOriginCallerAndAttachedCoinsGrantNothing`): with `testing.SetOriginCaller` set to the addressee, a relay realm still cannot pick up, and with it set to the sender, a relay cannot post in the sender's name. With `testing.SetOriginSend` attaching 1,000 GNOT, the ninth postcard from one sender is still refused.
- **The ladder** (`TestReclaim`, `TestSweep`, `z06`–`z08`): `Reclaim` one block before expiry and `Sweep` one block before the grace ends are refused; at the boundary they succeed, with events.
- **`Notify`** (`TestNotify`, `z11`, `example/shop`): a shop realm paid 1 GNOT by its caller (`// SEND:`) leaves a postcard; nobody can reclaim it; a stranger sweeps it after grace.
- **Caps** (`TestInboxCaps`, `z09`, `z10`): the 9th postcard from one sender and the 65th in one inbox are refused; the addressee clears the griefer's postcards and collects each stamp.
- **Render** (`TestRenderPages`, `TestRenderEscapesPostcardText`, `TestRenderMalformedPaths`): 27 malformed paths, none panics or echoes input.
- **Storage** (`z01`, `z02`, `z_scale_*`, `evidence/refund-error`): `// Storage:` and `// Gas:` goldens at four sizes and per operation.

There are no sealed interfaces, so there is no interface embedding to attack (threat class 3).

## Deployment

Both realms went live on onyx-1 on 2026-12-04, each enabled by the package approvals oracle about 30 s after `addpkg`; gpas lists both as `passed` ([`07-gpas.txt`](evidence/onyx/07-gpas.txt)). `scripts/source-match.sh` reads every deployed `.gno` file back with `vm/qfile` and compares it byte for byte with the tag `deployed-onyx-1`: all 41 match ([`09-source-match.txt`](evidence/onyx/09-source-match.txt)). Since that tag only tests changed: a `gno fmt` pass over seven filetests and one new unit test. Every call was run with `-simulate only` first; the real transaction used gas used + 20 % and a fee of gas wanted ÷ 1000 + 1 ugnot (the +1 covers integer rounding at 1 ugnot per 1000 gas). Refused calls were then sent with `-simulate skip` so the chain records them. `scripts/stage.sh onyx` repeats the whole flow on fresh keys.

**Mainnet.** The same two packages were added to gnoland-1 on 2026-12-11 by the same key, so the paths are unchanged (`scripts/deploy.sh mainnet deployer`; [`01-deploy.txt`](evidence/gnoland-1/01-deploy.txt)). On mainnet a new package stays inert until the package approval service enables it: [gpas.gno.land](https://gpas.gno.land/) passed `v1` at 23:30 UTC and enabled it at 00:30 UTC on 2026-12-12, when the chain took its 39,321-byte storage deposit ([`03-live.txt`](evidence/gnoland-1/03-live.txt)). All 37 `.gno` files read back from gnoland-1 match the tag `deployed-gnoland-1` byte for byte ([`02-source-match.txt`](evidence/gnoland-1/02-source-match.txt)). `shop` is still in the review queue. The receipts and the judge-window postcards are on onyx-1; the mainnet realm starts empty.

## Limitations

- **The refund rule is the chain's, and it can change.** If `ugnot` is ever added to the bank's `restricted_denoms`, refunds go to the storage fee collector instead of the signer, and Stampback's stamps stop reaching addressees. It is empty on onyx-1 and on gnoland-1 as of 2026-12-04.
- **The addressee needs gas first.** An address that has never received coins cannot sign anything (`unknown address error`, [tested on onyx-1](evidence/onyx/06-unfunded.txt)), so its postcards wait until it is funded.
- **Realm addressees can never pick up.** A realm cannot sign a transaction, and relayed pickups are refused on purpose. Postcards to a realm's address go back to their sender after expiry, or to a sweeper.
- **The refund is the stamp ± a measured error,** usually within 21 bytes and at most about 1,000 bytes (0.1 GNOT) for the tree's first and last postcards. Every GNOT figure on the realm's pages is marked "≈".
- **`Notify` postcards are paid for by whoever signed the outer transaction,** not by the realm whose name they carry. Integrators must tell their users.
- **Coins sent with a call (`-send`) are not refunded.** The realm never reads them and cannot move them, so they stay at the realm's address for good. Don't attach coins.
- **The `maketx run` refusal is tested locally only.** On onyx-1, `maketx run` is restricted to the seeded member, so the `/e/` cases are covered by unit tests and goldens.
- **One inbox per address, public.** Everything on chain is readable by anyone, and so is every postcard. The cap of 64 per inbox and 8 per sender bounds flooding; it does not stop it. A flood costs the flooder about 0.23 GNOT a postcard, and the addressee collects it.
- **`Post` gets dearer as an inbox fills:** about 362 k gas per postcard already waiting, 28.6 M (≈ 0.029 GNOT) when 63 are. A counter per inbox and sender would make it constant, but the counter's bytes would be charged to the first postcard and refunded to whoever deleted the last, so stamps would stop matching refunds. v1 keeps the walk, bounded by the cap of 64.
- **There is no `proof` page.** The realm is immutable and has no owner, so it cannot list receipts of later transactions without adding an admin role. The receipts live in this repository.

## Notes on the sources

Places where the documentation and the code disagree, and what this repository did:

- `docs/resources/gno-testing.md` suggests `gno test -run "_filetest.gno" .`. At v1.8.0 the `-run` filter is split on `/` and matched per element against `./<file>`, so that pattern selects nothing and prints `ok`. Use `-run '^\./z_'` (or no `-run`).
- `gno fmt` has no `-l` and does not descend into `filetests/`: `gno fmt -diff ./realm` passed while seven filetests were unformatted. `scripts/verify.sh` names every `filetests/` folder.
- The gno repository's [`AGENTS.md`](https://github.com/gnolang/gno/blob/v1.8.1/AGENTS.md) says a `cur.IsCurrent()` check is always true in a crossing function, while the review checklist and the harness ask for one. Stampback does the check in helpers that receive the realm value as an ordinary argument, where it is meaningful.
- `OriginSend` lives in `chain/runtime/unsafe` at v1.8.x, which `AGENTS.md` says not to import beside `cur`. So Stampback does not check attached coins (see Limitations).
- Issue #6248 (a private package re-upload releases no deposit) does not touch Stampback: the realm is public and never re-uploaded.
- GnoScan lists no onyx-1 network; the receipt links open it in custom-network mode against the onyx-1 RPC and indexer.

## Project structure

```
realm/                 the realm, gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1 (643 lines of Gno)
  stampback.gno        state and the exported functions
  card.gno             the record format
  render.gno           the pages
  *_test.gno           unit tests
  filetests/           golden filetests: callers, ladder, Notify, caps, scale
example/shop/          a realm that leaves postcards through Notify (deployed)
evidence/              measurements, not part of the realm: about 1,200 generated filetests and the onyx-1 receipts
  onyx/                receipts, gnokey output, live page checks, the attacker realm (deployed)
  refund-error/        48 random-order posts and pickups, one filetest per prefix
  probes/              the throwaway realms that chose the layout (own workspaces)
  transcripts/         verify runs, audit harness report, local gnodev run, loop list
audit/                 audit-pattern-harness records for this realm
scripts/               bootstrap, verify, deploy, stage, seed, judging-window seed, stray addresses, source match, gas curve, golden generation, tables
video/                 the pipeline that films the demo video on onyx-1 (see video/README.md)
docs/                  the post office page, served by GitHub Pages: reads the realm through the onyx-1 RPC
.github/assets/        the logo
```

## Roadmap

- [x] Realm `v1` and the example shop deployed on onyx-1, source matched byte for byte (2026-12-04)
- [x] Refused attacks recorded on chain from a second address (receipts 4, 9, 10)
- [x] Expiry ladder exercised on chain: the sender's take-back (receipt 17)
- [x] Judging window: 48 postcards that open to `Sweep` one every two hours, 2026-12-17 to 2026-12-20 (receipt 18)
- [x] A post office page that shows live postcards and builds each command with a sized fee
- [x] First sweeps on onyx-1: postcards #12, #6 and #8, each refunding about 225,000 ugnot to the sweeper (receipts 19 to 21, 2026-12-06)
- [x] Adena signs from the post office page: receipt 21, with a fee of 9,793 ugnot proposed by Adena
- [ ] Show how Adena's activity list displays the storage refund (a screenshot)
- [ ] Deploy the same code to gnoland-1
- [ ] Invite realm authors to integrate `Notify`; no other realm calls it yet

## License

This repository does not include a license yet.

## Acknowledgements

Built for the [Gnome Tavern hackathon](https://dorahacks.io/hackathon/gnome-tavern/detail). Stampback uses the `avl`
and `sanitize` packages published on gno.land and was checked with the official audit-pattern harness. It is an
independent project, not affiliated with or endorsed by Gno.land.
