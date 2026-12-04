# Storage probes (design evidence)

Throwaway realms used to decide the storage layout before writing the real
realm. Each folder is its own workspace (it has a `gnowork.toml`), so
`gno test ./...` at the repository root does not run these 1,081 filetests;
run them from inside a probe folder.
Every number below comes from the `// Storage:` and `// Gas:` lines of golden
filetests in these folders. `gno test` at `v1.8.0` and at `v1.8.1` (what onyx-1
runs) produce byte-identical goldens.

Reproduce one probe (from inside its folder, which holds a `gnowork.toml`):

```sh
cd evidence/probes/removal/r/box
gno test -v -run '^\./.*_filetest' .          # check the recorded goldens
```

Note on `gno test -run "_filetest.gno" .`: at v1.8.0 the `-run` filter is split
on `/` and matched element by element against `./<file>`, so that literal
pattern selects nothing and the command prints `ok` without running a single
filetest. `-run '^\./.*_filetest'` selects them.

## 1. `deposit-to-deleter/`: who gets the refund

Two accounts on a local `gnodev` v1.8.0 node. A leaves a ~100 character note for
B; B deletes it.

| tx | signer | storage delta | deposit effect | total tx cost |
|---|---|---|---|---|
| `Leave` | A | +777 bytes | 77,700 ugnot locked from A | 77,700 ugnot + gas fee |
| `Pickup` (by a third address) | C | rejected: `not the addressee` | none | gas only |
| `Pickup` | B | −777 bytes | **77,700 ugnot refunded to B** | **−74,700 ugnot** |

The refund goes to whoever signs the transaction that frees the bytes, not to
whoever paid for them (`processStorageDeposit` in `gno.land/pkg/sdk/vm/keeper.go`;
`restricted_denoms` is empty on onyx-1 and on mainnet).

## 2. `removal/`: does removing a note actually free its bytes?

Cumulative bytes held by the realm. One inbox: leave three notes, then pick up #2, #1, #3.

| layout / removal | +1 | +2 | +3 | −#2 | −#1 | −#3 |
|---|---|---|---|---|---|---|
| `avl[addr] → *inbox{[]note}`, rebuild exact-size slice | 2854 | 3600 | 4326 | 3600 | 2874 | 20 |
| same, shift in place and zero the tail | 2855 | 3601 | 4327 | 4142 | 3952 | 20 |
| same, `append(s[:i], s[i+1:]...)` | 2855 | 3601 | 4327 | **4332** | **4332** | 20 |
| `avl[addr] → []note` value | 2122 | 2848 | 3574 | 2848 | 2122 | 20 |
| one `avl` node per note | 1746 | 4489 | 7232 | 4494 | 1751 | 20 |
| `map[address][]note` | 1248 | 1974 | 2700 | 1974 | 1248 | 20 |

With the idiomatic `append(s[:i], s[i+1:]...)` removal the backing array keeps
its length and the stale tail element, so a pickup frees **nothing** until the
list is empty: in a 16-note inbox drained one at a time, the first 15 pickups
refunded zero bytes. Rebuilding an exact-size slice frees each note's bytes on
the pickup that removes it.

## 3. `fields/`: what a note costs per field

Bytes added by the 3rd note in an existing list (101-character text):

| note encoding | bytes |
|---|---|
| struct, 5 fields | 724 |
| struct, 4 fields | 685 |
| struct, 3 fields | 646 |
| struct, 2 strings (meta + text) | 621 |
| one packed string | 223 |

## 4. `index/`: B+ tree vs AVL

R recipients with one note each (packed string values unless noted).

| index | bytes at R=256 | bytes per note | gas per insert (R 128→256) | first entry |
|---|---|---|---|---|
| `bptree`, flat key `<to>/<id>` | 214,414 | 838 | 240,949 | 5,121 |
| `bptree`, flat key, struct value | 344,245 | 1,345 | 240,077 | 5,625 |
| `bptree[addr] → []note` | 440,923 | 1,722 | 243,982 | 5,999 |
| `avl`, flat key `<to>/<id>` | 578,906 | 2,261 | 460,102 | 1,241 |
| `avl[addr] → []string` | 669,745 | 2,616 | 497,648 | 1,600 |

After every note is picked up, each layout keeps only 20 to 24 bytes (the id
counter and an empty tree root).

## 5. `per-record/`: does each pickup refund what its own postcard cost?

`per-record/three-indexes/` holds the layouts with extra indexes (B, C, A, D in
`gen.py`), `per-record/one-index/` the single-index and per-inbox layouts
(E, F, G). Regenerate with `python3 gen.py three-indexes BCAD` or
`python3 gen.py one-index EFG`, then fill the goldens from inside `r/ix`.

48 postcards to 12 addressees (uneven), then picked up in a random order
(`ops.txt`, seed 7). Per-operation bytes are the difference between consecutive
prefix filetests. "refund − own charge" compares what a pickup freed with what
posting that same postcard locked.

| layout | post charge (median / max) | refund − own charge (median, within ±50 B) | gas post / pick (median) | residual |
|---|---|---|---|---|
| `bptree` id + addressee index + sender index | 1,499 / 30,279 B | −42, 35 of 48 | 351k / 448k | 48 B |
| `bptree` id + addressee index | 1,049 / 20,244 B | −28, 39 of 48 | 258k / 293k | 36 B |
| `bptree` keyed `to/id` only | 604 / 10,272 B | −15, 44 of 48 | 173k / 182k | 20 B |
| `avl` id + addressee index + sender index | 6,408 / 6,496 B | 0, 43 of 48 | 869k / 683k | 48 B |
| `avl` keyed `to/id` only | 2,251 / 2,270 B | 0, 46 of 48 | 302k / 250k | 24 B |
| `avl[to] → []string`, exact-size rebuild | 230 / 2,622 B | 0, 35 of 48 | 183k / 215k | 24 B |

- `bptree` allocates whole nodes (about 10 KB at the default fanout of 32), so
  the post that creates a leaf pays about 1 GNOT and the pickup that frees it
  receives about 1 GNOT: a lottery, not a stamp.
- One `avl` node per postcard gives the most predictable stamp (each pickup
  refunds its own charge to within 50 bytes for 46 of 48 postcards; tree
  rotations move up to about 1 KB between neighbours).
- A per-addressee packed list is ten times cheaper per postcard, but the first
  postcard to a new addressee carries the list's node (about 2.4 KB), which
  comes back to whoever empties that inbox.
- In every layout the total charged equals the total refunded to within a few
  dozen bytes, and the realm ends at its baseline once everything is gone.
