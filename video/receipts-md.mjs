// Prints the RECEIPTS.md rows for the transactions a take sent (out/receipts.json), numbered after the last row
// already in evidence/onyx/RECEIPTS.md; with --write, inserts them after that row.
//
//   node video/receipts-md.mjs [--write]

import { readFileSync, writeFileSync } from 'node:fs';
import { CAST, ROOT, OUT } from './config.mjs';

const FILE = `${ROOT}evidence/onyx/RECEIPTS.md`;
const md = readFileSync(FILE, 'utf8');
const lines = md.split('\n');
const rowIdx = lines.map((l, i) => (/^\| \d+ \|/.test(l) ? i : -1)).filter((i) => i >= 0);
const last = rowIdx.length ? Number(lines[rowIdx.at(-1)].split('|')[1]) : 0;
const known = new Set(lines.filter((l) => /^\| \d+ \|/.test(l)).map((l) => l.match(/txhash=([^&]+)/)?.[1]).filter(Boolean).map(decodeURIComponent));
const r = JSON.parse(readFileSync(`${OUT}receipts.json`, 'utf8'));
const num = (n) => Math.abs(n).toLocaleString('en-US');
const name = Object.fromEntries(Object.values(CAST).map((c) => [c.key, c.key]));
const link = (h) => `[\`${h}\`](https://gnoscan.io/transactions/details?txhash=${encodeURIComponent(h)}&type=custom&rpcUrl=https%3A%2F%2Frpc.onyx.testnets.gno.land&indexerUrl=https%3A%2F%2Findexer.onyx.testnets.gno.land) / \`${Buffer.from(h, 'base64').toString('hex')}\``;

const what = {
  post: (x) => [`\`Post\` to reader, 72 h (video take; postcard #${x.id})`, CAST.sender.key, 'ok', `+${num(x.delta)} bytes, ${num(x.fee)} ugnot deposit`],
  stranger: (x) => [`\`PickUp\` by the intruder (video take)`, CAST.stranger.key, '**refused**', `\`${x.error}\``],
  relay: (x) => [`\`thief.Grab\` by the intruder (video take)`, CAST.stranger.key, '**refused**', `\`${x.error}\``],
  pickup: (x) => [`\`PickUp(${x.id})\` by the addressee (video take)`, CAST.addressee.key, 'ok', `−${num(x.delta)} bytes, **${num(x.refund)} ugnot refunded to reader; total tx cost −${num(x.total)} ugnot**`],
  notify: (x) => [`\`shop.Order\` → \`Notify\` to reader (video take; postcard #${x.id})`, CAST.addressee.key, 'ok', `+${num(x.delta)} bytes; the postcard names the shop realm as sender`],
};
const fresh = Object.entries(r).filter(([k, x]) => x.hash && what[k] && !known.has(x.hash)).sort((a, b) => a[1].height - b[1].height);
const rows = fresh.map(([k, x], i) => {
  const [tx, who, res, shows] = what[k](x);
  return `| ${last + 1 + i} | ${tx} | ${name[who] ?? who} | ${x.height} | ${res} | ${shows} | ${link(x.hash)} |`;
});
console.log(rows.join('\n') || '(no new transactions)');
if (process.argv.includes('--write') && rows.length) {
  lines.splice(rowIdx.at(-1) + 1, 0, ...rows);
  writeFileSync(FILE, lines.join('\n'));
  console.log(`inserted ${rows.length} rows into ${FILE}`);
}
