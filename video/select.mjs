// Writes out/take.json: every number the narration says, read from the committed evidence (goldens via
// scripts/tabulate.py, the verify transcripts, the audit report, the receipts) and from onyx-1 itself, plus the
// checks that the live shots can be filmed now (balances, inbox room). Refuses when a check fails.
//
//   node video/select.mjs

import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { CAST, OUT, ROOT, SB, SHOP, THIEF } from './config.mjs';
import { inbox, query, simulate } from './tx.mjs';

/** The postcard filmed in the live beats. */
export const TEXT = 'Saved you a seat by the fire. Bring the dice.';
export const TTL = '72';

const fail = (m) => { throw new Error(`select: ${m}`); };
const read = (p) => readFileSync(`${ROOT}${p}`, 'utf8');

// ── measured (goldens) ──────────────────────────────────────────────────────────────────────────────────────────
const tab = execFileSync('python3', [`${ROOT}scripts/tabulate.py`], { encoding: 'utf8' });
const scale = [...tab.matchAll(/^\| (\d+) \| (\d+) \| (\d+) B \([\d.]+ GNOT\) \| (\d+) B \| ([+-]\d+) B \| (\d+) B \| (\d+) B \|/gm)].map((m) => ({
  n: +m[1], perCard: +m[2], charge: +m[3], refund: +m[4], diff: +m[5], oldest: +m[6], drained: +m[7],
}));
if (scale.length !== 4) fail(`expected 4 scale rows from tabulate.py, got ${scale.length}`);
const seqM = tab.match(/Within ±16 B: (\d+) of (\d+)\. Within ±64 B: (\d+) of \d+\. Largest \|error\|: (\d+) B/);
if (!seqM) fail('no sequence summary in tabulate.py output');
const seq = { within16: +seqM[1], of: +seqM[2], within64: +seqM[3], worst: +seqM[4] };
const worstDiff = Math.max(...scale.map((r) => Math.abs(r.diff)));

// ── tests, audit, receipts (committed transcripts) ──────────────────────────────────────────────────────────────
const tests = {};
for (const v of ['v1.8.0', 'v1.8.1']) {
  const t = read(`evidence/transcripts/verify-${v}.txt`);
  if (/^--- FAIL/m.test(t) || /^\[exit [1-9]/m.test(t)) fail(`verify-${v}.txt has a failure`);
  tests[v] = { pass: (t.match(/^--- PASS/gm) ?? []).length, unit: (t.match(/^--- PASS: Test/gm) ?? []).length };
}
if (tests['v1.8.0'].pass !== tests['v1.8.1'].pass) fail('the two toolchains ran different numbers of tests');
const audit = read('evidence/transcripts/audit-harness.md');
const auditRules = (audit.match(/status: `PASS`/g) ?? []).length;
if (auditRules !== 10 || /status: `FAIL`/.test(audit)) fail('the audit report is not 10 of 10 PASS');
const rc = read('evidence/onyx/RECEIPTS.md');
const receiptRows = rc.split('\n').filter((l) => /^\| \d+ \|/.test(l));
const refusedRows = receiptRows.filter((l) => l.includes('**refused**'));
// The hook: the first pickup on onyx-1 (receipt 5), as gnokey printed it.
const stage03 = read('evidence/onyx/03-stage.txt');
const sec3all = stage03.slice(stage03.indexOf('### 3.'), stage03.indexOf('### 4.'));
const sec3 = sec3all.slice(sec3all.indexOf('\nOK!')); // the broadcast, not the simulation before it
const hook = {
  receipt: 5,
  height: +sec3.match(/^HEIGHT:\s+(\d+)/m)[1],
  refund: +sec3.match(/^STORAGE REFUND:\s+(\d+)ugnot/m)[1],
  total: +sec3.match(/^TOTAL TX COST:\s+(-\d+)ugnot/m)[1],
};
if (!receiptRows.find((l) => l.startsWith(`| ${hook.receipt} |`))?.includes(String(hook.height))) fail('receipt 5 in RECEIPTS.md is not the block 03-stage.txt names');
const relayRefusedForAddressee = receiptRows.find((l) => /^\| 10 \|/.test(l) && l.includes('**refused**') && l.includes('| reader |'));
if (!relayRefusedForAddressee) fail('receipt 10 (the addressee refused through the relay) is not in RECEIPTS.md');
const r10 = { receipt: 10, height: +relayRefusedForAddressee.split('|')[4].trim() };

// ── onyx-1, now ─────────────────────────────────────────────────────────────────────────────────────────────────
const ugnot = (a) => Number(query(`bank/balances/${a}`).replace(/[^0-9]/g, '') || 0);
for (const [role, c] of Object.entries(CAST)) {
  const b = ugnot(c.addr);
  if (b < 2_000_000) fail(`${role} (${c.key}) has ${b} ugnot; fund it from the onyx-1 faucet first`);
}
const ids = inbox(CAST.addressee.addr);
if (ids.length > 60) fail(`the addressee's inbox holds ${ids.length} postcards; pick some up first`);
const md = query('vm/qrender', `${SB}:to/${CAST.addressee.addr}`);
const fromShop = (md.match(new RegExp(`from realm \`${SHOP.replace(/[/.]/g, '\\$&')}\``, 'g')) ?? []).length;
if (fromShop >= 7) fail(`the shop already has ${fromShop} postcards waiting there (8 is the cap); pick some up first`);
query('vm/qfile', THIEF); // the attacker realm must exist
// The stamp the post beat will show, as the chain predicts it now.
const sim = await simulate(CAST.sender.key, SB, 'Post', [CAST.addressee.addr, TEXT, TTL]);
if (!sim.delta || !sim.fee || sim.error) fail(`the Post simulation failed: ${JSON.stringify(sim)}`);

const take = {
  at: new Date().toISOString(),
  text: TEXT,
  ttl: TTL,
  cast: CAST,
  stamp: { bytes: sim.delta, ugnot: sim.fee, gnot: (sim.fee / 1e6).toFixed(2), gas: sim.gasUsed },
  scale,
  worstDiff,
  seq,
  tests,
  auditRules,
  receipts: { rows: receiptRows.length, refused: refusedRows.length },
  hook,
  relayAddressee: r10,
  inboxBefore: ids,
};
mkdirSync(OUT, { recursive: true });
writeFileSync(`${OUT}take.json`, JSON.stringify(take, null, 1));
console.log(`take: stamp ${take.stamp.bytes} B = ${take.stamp.ugnot} ugnot (≈ ${take.stamp.gnot} GNOT); δ ≤ ${worstDiff} B at scale; ` +
  `${seq.within16}/${seq.of} within ±16 B; tests ${tests['v1.8.0'].pass} (${tests['v1.8.0'].unit} unit); audit ${auditRules}/10; ` +
  `receipts ${take.receipts.rows} (${take.receipts.refused} refused); inbox ${ids.join(',')}`);
