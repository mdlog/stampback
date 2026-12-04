// The demo's beats: what is on screen, the label it carries, what the narration says, and the on-screen actions
// anchored to spoken phrases. The narration is a template over out/take.json (select.mjs). The on-chain beats run
// their transaction on onyx-1 just before they are filmed (prepare) and refuse to be filmed when the chain answers
// differently from what the narration says.
//
//   node video/beats.mjs        dump narration (display + spoken text) to out/beats.json for tts.py / captions.py

import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { CAST, OUT, REPO, ROOT, SB, SHOP, THIEF, page, shopPage, short } from './config.mjs';
import { endCard, plain, stage, tableCard } from './scenes.mjs';
import { call } from './tx.mjs';

/** How the voice says a written token; captions keep the written form. */
export const PRONOUNCE = { GNOT: 'G-not', gnoweb: 'gno web', Notify: 'Notify', '1.8.0': 'one point eight point zero', '1.8.1': 'one point eight point one' };

/** Full-width terminal, clear of the label row above and the captions below. */
const FULL = [60, 92, 1800, 772];
const num = (n) => n.toLocaleString('en-US');

/** gnokey's output as shown: the receipt lines, without the long EVENTS JSON and the empty INFO line; for a refused
 * call, without the Go stack trace (the realm's own message is kept). */
function shown(out) {
  const lines = out.split('\n');
  const end = lines.findIndex((l) => /^TX HASH:/.test(l));
  const head = (end >= 0 ? lines.slice(0, end + 1) : lines).filter((l) => !/^(EVENTS|INFO):/.test(l) && !/^\s+\d+\s+\//.test(l) && !/^(Msg Traces|Stack Trace|Stacktrace)/.test(l));
  const why = lines.find((l) => /^Data: stampback: /.test(l));
  return why && !head.includes(why) ? [...head, why] : head;
}

function terminal(cap, title) {
  return stage({
    windows: [{
      id: 'T', title: `${title}   ·   R = gno.land/r/g107…3vfx/stampback/v1   NET = onyx-1`, box: FULL, font: 25, wrap: true, lh: 1.42, compact: true,
      blocks: [{ cwd: '~/stampback', cmd: cap.cmd, lines: shown(cap.out), shown: false }],
    }],
  });
}

/** The receipts the live beats wrote (record.mjs keeps them in out/receipts.json). */
const receipts = () => (existsSync(`${OUT}receipts.json`) ? JSON.parse(readFileSync(`${OUT}receipts.json`, 'utf8')) : {});
const postId = () => {
  const id = receipts().post?.id;
  if (!id) throw new Error('no postcard id yet: film the "post" beat first');
  return id;
};
// Source labels (docs/VIDEO_SCRIPT.md): one per shot; nothing recorded is labelled live.
const LIVE_PAGE = [['onyx-1 · live page', 'live']];
const block = (height) => `onyx-1 · live · sent just now · block ${num(height)}`;
const recorded = (receipt, height) => `onyx-1 · recorded 2026-12-04 · receipt ${receipt} · block ${num(height)}`;
const ugnotStr = (n) => `${n < 0 ? '−' : ''}${num(Math.abs(n))} ugnot`;

export function beats(take) {
  const A = CAST.addressee.addr;
  const state = {}; // the live captures of this run
  const pre = (cap, want) => {
    if (want.error ? !cap.error?.includes(want.error) : cap.error) throw new Error(`the chain answered "${cap.error}", the narration expects ${want.error ?? 'success'}`);
    if (!cap.hash || !cap.height) throw new Error(`no transaction hash in:\n${cap.out}`);
  };
  const hi = Math.max(...take.scale.map((r) => r.n));

  return [
    {
      id: 'open',
      chapter: 'A realm on Onyx',
      narration:
        "This is Stampback, a realm on the Onyx testnet. What you see is the realm's own page, drawn by gnoweb from its Render function: no frontend, no backend. " +
        'Picking up a postcard here costs less than nothing, because the chain refunds its stamp to the addressee.',
      open: { url: page(), ready: 'h1' },
      chip: 'onyx.testnets.gno.land/r/g107…3vfx/stampback/v1',
      actions: [
        { at: 'This is Stampback', do: (h) => h.label(LIVE_PAGE) },
        { at: "the realm's own page", do: (h) => h.hl('main h1') },
        {
          at: 'Picking up a postcard',
          do: async (h) => {
            await h.unhl();
            await h.lower(`A pickup on Onyx: total tx cost ${ugnotStr(take.hook.total)}`, `${recorded(take.hook.receipt, take.hook.height)} · storage refund ${ugnotStr(take.hook.refund)}`, 'ok');
          },
        },
      ],
      holdAfterMs: 1200,
      minMs: 9000,
    },
    {
      id: 'stamp',
      chapter: 'The stamp',
      narration:
        'Every byte a realm stores locks a deposit from whoever signs the transaction. When those bytes are deleted, the chain refunds the deposit to whoever signs the deletion. ' +
        'Stampback only decides who may sign it, and when.',
      open: { url: page(), ready: 'h1' },
      chip: 'onyx.testnets.gno.land/r/g107…3vfx/stampback/v1',
      actions: [
        { at: 'Every byte', do: async (h) => { await h.label(LIVE_PAGE); await h.hlText('Leaving a postcard stores about'); } },
        { at: 'Stampback only decides', do: (h) => h.scrollTo('h2', { text: 'Rules', ms: 900 }) },
        { at: 'Stampback only decides', offsetMs: 950, do: (h) => h.hl('main table >> nth=1') },
      ],
      holdAfterMs: 600,
      minMs: 9000,
    },
    {
      id: 'post',
      chapter: 'Sending a postcard',
      narration:
        `A sender leaves a postcard for an address. The chain locks about ${take.stamp.gnot} GNOT from the sender: the deposit for its bytes. ` +
        'That is the stamp. The postcard now waits on its own public page.',
      async prepare() {
        const cap = await call(CAST.sender.key, SB, 'Post', [A, take.text, take.ttl]);
        pre(cap, {});
        if ((cap.fee / 1e6).toFixed(2) !== take.stamp.gnot) throw new Error(`the stamp is ${cap.fee} ugnot, the narration says ${take.stamp.gnot} GNOT: run select.mjs and tts.py post again`);
        state.post = cap;
        this.open = { url: page(`to/${A}/${cap.id}`), ready: 'h1' };
        return { id: cap.id, height: cap.height, hash: cap.hash, delta: cap.delta, fee: cap.fee, total: cap.total, cmd: cap.cmd };
      },
      open: { url: page(), ready: 'h1' }, // replaced by prepare: the new postcard's page, under the terminal
      overlay() { return terminal(state.post ?? { cmd: 'gnokey …', out: '' }, `${CAST.sender.key} · ${short(CAST.sender.addr)} · sender`); },
      actions: [
        { at: 'A sender leaves', do: async (h) => { await h.label([[block(state.post?.height ?? 0), 'live']]); await h.s('type', 'T', 0, 1700); } },
        { at: 'The chain locks', do: (h) => h.s('out', 'T', 0, 500) },
        { at: 'The chain locks', offsetMs: 700, do: (h) => h.s('hl', 'T', 'STORAGE FEE', 'ok') },
        { at: 'That is the stamp', do: (h) => h.s('tag', 'T', 'STORAGE FEE', 'the stamp', 'ok') },
        { at: 'The postcard now waits', do: async (h) => { await h.unoverlay(); h.chip(`…/stampback/v1:to/${short(A)}/${state.post?.id ?? ''}`); await h.label(LIVE_PAGE); await h.hl('main h1'); } },
        { at: 'own public page', offsetMs: 400, do: (h) => h.hlText('stamp ≈', true) },
      ],
      holdAfterMs: 900,
      minMs: 12000,
    },
    {
      id: 'stranger',
      chapter: 'Refused: a stranger',
      narration:
        "A stranger tries to pick it up, and is refused. The realm looks a postcard up under the caller's own address, so nobody can even reach someone else's postcard. " +
        'The refusal is on chain, with a hash.',
      async prepare() {
        const cap = await call(CAST.stranger.key, SB, 'PickUp', [String(postId())], { skip: true });
        pre(cap, { error: 'is waiting for you' });
        state.stranger = cap;
        return { height: cap.height, hash: cap.hash, error: cap.error, cmd: cap.cmd };
      },
      overlay() { return terminal(state.stranger ?? { cmd: 'gnokey …', out: '' }, `${CAST.stranger.key} · ${short(CAST.stranger.addr)} · a stranger`); },
      actions: [
        { at: 'A stranger tries', do: async (h) => { await h.label([[block(state.stranger?.height ?? 0), 'live']]); await h.s('type', 'T', 0, 1500); } },
        { at: 'and is refused', do: (h) => h.s('out', 'T', 0, 400) },
        { at: 'and is refused', offsetMs: 500, do: (h) => h.s('hl', 'T', 'Data: stampback', 'bad') },
        { at: 'The refusal is on chain', do: (h) => h.s('hl', 'T', 'TX HASH', 'hl', true) },
      ],
      holdAfterMs: 500,
      minMs: 9000,
    },
    {
      id: 'relay',
      chapter: 'Refused: a relay realm',
      narration:
        'Relaying the call through another realm is refused as well. The chain refunds whoever signs, so Stampback accepts a pickup only straight from an account, ' +
        'never through a realm or a script. On Onyx, that holds even for the addressee.',
      async prepare() {
        const cap = await call(CAST.stranger.key, THIEF, 'Grab', [String(postId())], { skip: true });
        pre(cap, { error: 'must be called directly by an account' });
        state.relay = cap;
        return { height: cap.height, hash: cap.hash, error: cap.error, cmd: cap.cmd };
      },
      overlay() { return terminal(state.relay ?? { cmd: 'gnokey …', out: '' }, `${CAST.stranger.key} · calls its own realm, which calls PickUp`); },
      actions: [
        { at: 'Relaying the call', do: async (h) => { await h.label([[block(state.relay?.height ?? 0), 'live']]); await h.s('type', 'T', 0, 1500); } },
        { at: 'Relaying the call', offsetMs: 1700, do: (h) => h.lower('the realm g12mw…/thief', 'func Grab(cur realm, id uint64) { stampback.PickUp(cross(cur), id) }', 'neutral') },
        { at: 'is refused as well', do: (h) => h.s('out', 'T', 0, 400) },
        { at: 'is refused as well', offsetMs: 500, do: (h) => h.s('hl', 'T', 'Data: stampback', 'bad') },
        { at: 'The chain refunds whoever', do: (h) => h.unlower() },
        {
          at: 'that holds even for the addressee',
          do: (h) => h.lower('The addressee, through the same relay: refused', `${recorded(take.relayAddressee.receipt, take.relayAddressee.height)} · thief.Grab signed by the addressee`, 'neutral'),
        },
      ],
      holdAfterMs: 1200,
      minMs: 9000,
    },
    {
      id: 'pickup',
      chapter: 'The addressee picks it up',
      narration:
        'Now the addressee picks it up. The realm deletes the postcard, and the chain refunds the deposit for its bytes to the addressee. ' +
        "The fee is smaller than the refund, so this transaction's total cost is negative. And the postcard is gone.",
      async prepare() {
        const id = postId();
        const cap = await call(CAST.addressee.key, SB, 'PickUp', [String(id)]);
        pre(cap, {});
        if (!(cap.refund > 0) || !(cap.total < 0)) throw new Error(`refund ${cap.refund}, total ${cap.total}: the narration says the total is negative`);
        state.pickup = cap;
        this.open = { url: page(`to/${A}/${id}`), ready: 'h1' };
        return { id, height: cap.height, hash: cap.hash, delta: cap.delta, refund: cap.refund, total: cap.total, cmd: cap.cmd };
      },
      open: { url: page(), ready: 'h1' },
      overlay() { return terminal(state.pickup ?? { cmd: 'gnokey …', out: '' }, `${CAST.addressee.key} · ${short(CAST.addressee.addr)} · the addressee`); },
      actions: [
        { at: 'Now the addressee', do: async (h) => { await h.label([[block(state.pickup?.height ?? 0), 'live']]); await h.s('type', 'T', 0, 1500); } },
        { at: 'The realm deletes', do: (h) => h.s('out', 'T', 0, 500) },
        { at: 'refunds the deposit', do: (h) => h.s('hl', 'T', 'STORAGE REFUND', 'ok') },
        { at: 'total cost is negative', do: (h) => h.s('hl', 'T', 'TOTAL TX COST', 'ok', true) },
        { at: 'total cost is negative', offsetMs: 300, do: (h) => h.s('tag', 'T', 'TOTAL TX COST', 'negative', 'ok') },
        { at: 'And the postcard is gone', do: async (h) => { await h.unoverlay(); h.chip(`…/stampback/v1:to/${short(A)}/${state.pickup ? receipts().pickup?.id ?? '' : ''}`); await h.label(LIVE_PAGE); await h.hlText('is not waiting in that inbox'); } },
      ],
      holdAfterMs: 1600,
      minMs: 12000,
    },
    {
      id: 'ladder',
      chapter: 'Expiry: take back, then sweep',
      narration:
        'If nobody collects a postcard, its sender may take the stamp back once it expires. A day after that, anyone may sweep it and keep the refund, ' +
        "so forgotten postcards don't pile up. This one, sent with a one-hour expiry, was taken back on Onyx.",
      open: { url: page(), ready: 'h1' },
      chip: 'onyx.testnets.gno.land/r/g107…3vfx/stampback/v1',
      before: (h) => h.scrollTo('h2', { text: 'Rules', ms: 50 }),
      overlay: null,
      actions: [
        { at: 'If nobody collects', do: async (h) => { await h.label(LIVE_PAGE); await h.hl('main table >> nth=1'); } },
        {
          at: 'This one, sent with',
          do: async (h) => {
            const file = 'evidence/onyx/10-reclaim.txt';
            // The broadcast transaction's receipt (after OK!), without the simulation that sized it.
            const all = readFileSync(`${ROOT}${file}`, 'utf8').split('\n');
            const lines = all.slice(all.indexOf('OK!')).filter((l) => l.trim() && !/^(EVENTS|INFO):/.test(l));
            const height = lines.find((l) => /^HEIGHT:/.test(l))?.match(/\d+/)?.[0];
            await h.overlay(stage({
              windows: [{
                id: 'T', title: 'deployer · the sender · Reclaim(reader, 2), recorded in the repository', box: FULL, font: 25, wrap: true, lh: 1.42, compact: true,
                blocks: [{ cwd: '~/stampback', cmd: `sed -n '/^OK!/,/^TX HASH/p' ${file} | grep -v 'EVENTS\\|INFO'`, lines, shown: true }],
              }],
            }));
            const row = readFileSync(`${ROOT}evidence/onyx/RECEIPTS.md`, 'utf8').split('\n').find((l) => /^\| \d+ \|/.test(l) && l.includes(`| ${height} |`));
            if (!row) throw new Error(`block ${height} of ${file} is not in RECEIPTS.md`);
            await h.label([[recorded(Number(row.split('|')[1]), Number(height)), 'rec']]);
            await h.s('hl', 'T', 'STORAGE REFUND', 'ok');
          },
        },
      ],
      holdAfterMs: 2200,
      minMs: 11000,
    },
    {
      id: 'notify',
      chapter: 'Notify: postcards from realms',
      narration:
        'Other realms can leave postcards too. This example shop calls Notify whenever someone orders. ' +
        'The postcard names the shop as its sender, and the account that signed the order pays the stamp.',
      async prepare() {
        const cap = await call(CAST.addressee.key, SHOP, 'Order', ['a lantern']);
        pre(cap, {});
        if (!cap.id) throw new Error('the order printed no postcard id');
        state.notify = cap;
        return { id: cap.id, height: cap.height, hash: cap.hash, delta: cap.delta, fee: cap.fee, cmd: cap.cmd };
      },
      open: { url: shopPage(), ready: 'h1' },
      chip: 'onyx.testnets.gno.land/r/g107…3vfx/stampback/shop',
      actions: [
        { at: 'Other realms can', do: (h) => h.label(LIVE_PAGE) },
        { at: 'This example shop', do: (h) => h.hlText('Ordering leaves you a postcard') },
        {
          at: 'calls Notify whenever',
          do: async (h) => {
            await h.overlay(terminal(state.notify ?? { cmd: 'gnokey …', out: '' }, `${CAST.addressee.key} · orders from the shop`));
            await h.label([[block(state.notify?.height ?? 0), 'live']]);
            await h.s('type', 'T', 0, 900);
            await h.s('out', 'T', 0, 300);
            await h.s('hl', 'T', 'STORAGE FEE', 'ok');
          },
        },
        {
          at: 'The postcard names the shop',
          do: async (h) => {
            await h.goto(page(`to/${A}/${state.notify?.id ?? receipts().notify?.id}`), 'h1', `…/stampback/v1:to/${short(A)}/${state.notify?.id ?? ''}`);
            await h.label(LIVE_PAGE);
            await h.hl('main h3');
          },
        },
        { at: 'pays the stamp', do: (h) => h.hlText('stamp ≈', true) },
      ],
      holdAfterMs: 1200,
      minMs: 10000,
    },
    {
      id: 'numbers',
      chapter: 'Measured',
      narration:
        `Is the refund really the stamp? Golden tests measure it with one to ${num(hi)} postcards stored: a pickup refunds within ${take.worstDiff} bytes of what its post locked. ` +
        "Only a tree's first and last postcard can be off by about a thousand bytes. The realm imports no banker: every coin moves through the chain's own storage accounting.",
      open: {
        html: tableCard({
          kicker: 'realm/filetests/z_scale_* · gno test checks every number',
          title: 'What a post locks, what its pickup refunds',
          head: ['postcards stored', 'post locks', 'pickup refunds', 'difference'],
          rows: take.scale.map((r) => [num(r.n), `${num(r.charge)} bytes`, `${num(r.refund)} bytes`, `${String(r.diff).replace('-', '−')} bytes`]),
          hi: [3],
          note: `evidence/refund-error: ${take.seq.within16} of ${take.seq.of} pickups in random order within ±16 bytes; the worst, ${num(take.seq.worst)} bytes, is the tree's first or last postcard.`,
        }),
      },
      chip: 'github.com/mdlog/stampback · README, "The numbers"',
      actions: [{ at: 'Is the refund', do: (h) => h.label([['golden test · gno test, v1.8.0 and v1.8.1', 'rec']]) }],
      holdAfterMs: 600,
      minMs: 10000,
    },
    {
      id: 'proof',
      chapter: 'Receipts',
      narration:
        `Every transaction you saw is on Onyx with its hash, the refused ones included. ${take.tests['v1.8.0'].pass} tests pass on gno 1.8.0 and 1.8.1, ` +
        `and the official audit-pattern harness reports zero hits across its ${take.auditRules} rules.`,
      open: { url: `${REPO}/blob/main/evidence/onyx/RECEIPTS.md`, ready: 'article table' },
      chip: 'github.com/mdlog/stampback/blob/main/evidence/onyx/RECEIPTS.md',
      before: (h) => h.scrollTo('article table', { ms: 50, pad: 140 }),
      actions: [
        { at: 'Every transaction', do: (h) => h.label([['github · receipts recorded on onyx-1, 2026-12-04', 'rec']]) },
        { at: 'the refused ones', do: (h) => h.hl('article table tr:has-text("by the intruder")') },
      ],
      holdAfterMs: 800,
      minMs: 9000,
    },
    {
      id: 'end',
      chapter: null,
      narration: 'Stampback: postcards whose stamp the addressee collects. The code, the tests and every receipt are on GitHub.',
      open: {
        html: endCard({
          name: 'Stampback',
          tag: 'Postcards whose stamp the addressee collects. One realm, rendered by gnoweb, live on onyx-1.',
          pills: ['github.com/mdlog/stampback', `${SB.replace(/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/, 'g107…3vfx')} · onyx-1`],
        }),
      },
      chip: '',
      actions: [],
      holdAfterMs: 1500,
      minMs: 7000,
    },
  ];
}

/** Written tokens of a narration, each with its spoken form (for TTS) and its words as the voice says them. */
export function tokens(narration) {
  return narration
    .split(/\s+/)
    .filter(Boolean)
    .map((written) => {
      const m = written.match(/^(.*?)([.,:;!?]*)$/);
      const spoken = (PRONOUNCE[m[1]] ?? m[1]) + m[2];
      return { written, spoken, words: spoken.split(/\s+/) };
    });
}
export const spokenText = (narration) => tokens(narration).map((t) => t.spoken).join(' ');

if (import.meta.url === `file://${process.argv[1]}`) {
  const take = JSON.parse(readFileSync(`${OUT}take.json`, 'utf8'));
  const dump = beats(take).map((b) => ({
    id: b.id,
    chapter: b.chapter,
    minMs: b.minMs,
    tailMs: b.tailMs ?? 800,
    holdAfterMs: b.holdAfterMs ?? 0,
    narration: b.narration,
    spoken: spokenText(b.narration),
    tokens: tokens(b.narration).map(({ written, words }) => ({ written, words })),
  }));
  writeFileSync(`${OUT}beats.json`, JSON.stringify(dump, null, 2));
  console.log(`beats: ${dump.length}, words: ${dump.reduce((n, b) => n + b.tokens.length, 0)}`);
}
