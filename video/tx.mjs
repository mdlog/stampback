// Real gnokey calls on onyx-1 for the terminal shots, and the reads that check what a shot is about to claim.
//
// The command shown on camera is the command bash ran, with three shell variables left unexpanded so it fits:
//   R = the realm's package path, NET = "-chainid onyx-1 -remote <rpc>", PW = the keybase password file.
// Gas is the README's "Try it" setting, so a viewer can repeat the command as shown: 35 M (fee 35,001 ugnot) for the
// calls that walk an inbox (Post, and shop.Order through Notify; 28.6 M at 63 waiting), 12 M (fee 12,001) for the rest.
const gasFor = (func) => (func === 'Post' || func === 'Order' ? 35_000_000 : 12_000_000);
const gasArgs = (func) => `-gas-wanted ${gasFor(func)} -gas-fee ${gasFor(func) / 1000 + 1}ugnot`;

import { execFileSync } from 'node:child_process';
import { run } from './run.mjs';
import { GNOKEY, KEYHOME, PW, RPC, SB } from './config.mjs';

const ENV = { R: SB, NET: `-chainid onyx-1 -remote ${RPC}`, PW, PATH: `${GNOKEY.replace(/\/gnokey$/, '')}:${process.env.PATH}` };

/**
 * gnokey maketx call, broadcast. `skip` sends a call the simulation refuses, so the chain records the refusal.
 * @returns the capture (run.mjs) plus the parsed receipt fields.
 */
export async function call(signer, pkg, func, args, { skip = false } = {}) {
  const pkgArg = pkg === SB ? '"$R"' : pkg;
  const a = args.map((x) => `-args ${/^[\w.-]+$/.test(x) ? x : `"${x}"`}`).join(' ');
  const cmd = `gnokey maketx call -pkgpath ${pkgArg} -func ${func} ${a} ${gasArgs(func)}${skip ? ' -simulate skip' : ''} -broadcast $NET -insecure-password-stdin ${signer} < "$PW"`;
  const cap = await run(`${cmd.replace(/^gnokey /, `gnokey -home "${KEYHOME}" `)}`, { env: ENV });
  // Shown without the -home flag (where the keys live is not part of the call).
  cap.cmd = cmd;
  cap.out = cap.out.split('\n').filter((l) => !/^Enter password/.test(l)).join('\n');
  return { ...cap, ...receipt(cap.out) };
}

/** The same call with `-simulate only`: nothing is broadcast; returns the predicted receipt. */
export async function simulate(signer, pkg, func, args) {
  const a = args.map((x) => `-args ${/^[\w.-]+$/.test(x) ? x : `"${x}"`}`).join(' ');
  const cmd = `gnokey -home "${KEYHOME}" maketx call -pkgpath ${pkg} -func ${func} ${a} ${gasArgs(func)} -simulate only -broadcast $NET -insecure-password-stdin ${signer} < "$PW"`;
  const cap = await run(cmd, { env: ENV });
  return { ...receipt(cap.out), gasUsed: Number(cap.out.match(/^GAS USED:\s+(\d+)/m)?.[1] ?? NaN) };
}

/** The fields a shot quotes, from gnokey's output. */
export function receipt(out) {
  const num = (re) => { const m = out.match(re); return m ? Number(m[1]) : null; };
  return {
    height: num(/^HEIGHT:\s+(\d+)/m),
    hash: out.match(/^TX HASH:\s+(\S+)/m)?.[1] ?? null,
    delta: num(/^STORAGE DELTA:\s+(-?\d+) bytes/m),
    fee: num(/^STORAGE FEE:\s+(\d+)ugnot/m),
    refund: num(/^STORAGE REFUND:\s+(\d+)ugnot/m),
    total: num(/^TOTAL TX COST:\s+(-?\d+)ugnot/m),
    id: num(/^\((\d+) uint64\)/m),
    error: out.match(/^Data: (stampback: [^\n]+)/m)?.[1] ?? null,
  };
}

/** A read-only query (vm/qeval, vm/qrender, bank/balances, ...). */
export function query(path, data = '') {
  const out = execFileSync(GNOKEY, ['query', path, '-data', data, '-remote', RPC], { encoding: 'utf8' });
  return out.replace(/^height: \d+\n/, '').replace(/^data: /, '').replace(/\n$/, '');
}

/** Ids of the postcards waiting for addr, oldest first (from the realm's own inbox page). */
export function inbox(addr) {
  const md = query('vm/qrender', `${SB}:to/${addr}`);
  return [...md.matchAll(/^### Postcard #(\d+) /gm)].map((m) => Number(m[1]));
}

/** Seconds of the latest onyx-1 block. */
export async function chainTime() {
  const s = await (await fetch(`${RPC}/status`)).json();
  return Math.floor(Date.parse(s.result.sync_info.latest_block_time) / 1000);
}
