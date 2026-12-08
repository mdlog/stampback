// Stampback post office: reads the realm on onyx-1 through the RPC and builds the
// gnokey commands a visitor needs. It signs nothing itself.
'use strict';

const RPC = 'https://rpc.onyx.testnets.gno.land:443';
const CHAIN = 'onyx-1';
const SB = 'gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1';
const WEB = 'https://onyx.testnets.gno.land/r/g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx/stampback/v1';
const GRACE_MS = 24 * 3600 * 1000;
const GAS = { Post: 35000000, PickUp: 12000000, Reclaim: 12000000, Sweep: 12000000 };

// Inboxes nobody can sign for: postcards there wait until anyone may sweep them.
const OPEN_INBOXES = [
  { addr: 'g19g2dk0egr8rnaf82ctljlnplx7qf52spy70wkg', why: 'its key was made for the first seed and never signs' },
  { addr: 'g1jjwhexwt79wn82xnm3clerzcqk499u8heycrp6', why: 'SHA-256 of "stampback: sweepable postcards for Gnome Tavern judging, inbox A"' },
  { addr: 'g1c5wm2a7ku7w4pazkerg2v9xvpxx2gjf6v79342', why: 'SHA-256 of "stampback: sweepable postcards for Gnome Tavern judging, inbox B"' },
];

const $ = (id) => document.getElementById(id);
const fmtInt = (n) => n.toLocaleString('en-US');

function h(tag, attrs, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(attrs || {})) {
    if (v == null || v === false) continue;
    if (k === 'class') el.className = v;
    else if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else el.setAttribute(k, v === true ? '' : v);
  }
  for (const kid of kids.flat()) if (kid != null && kid !== false) el.append(kid.nodeType ? kid : String(kid));
  return el;
}

function svg(tag, attrs, ...kids) {
  const el = document.createElementNS('http://www.w3.org/2000/svg', tag);
  for (const [k, v] of Object.entries(attrs || {})) el.setAttribute(k, v);
  for (const kid of kids.flat()) if (kid != null) el.append(kid.nodeType ? kid : String(kid));
  return el;
}

// ---- chain access -------------------------------------------------------

const enc = new TextEncoder();
const dec = new TextDecoder();
const b64 = (s) => btoa(String.fromCharCode(...enc.encode(s)));
const unb64 = (s) => dec.decode(Uint8Array.from(atob(s || ''), (c) => c.charCodeAt(0)));

async function abci(path, data) {
  const res = await fetch(RPC, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ jsonrpc: '2.0', id: 1, method: 'abci_query', params: { path, data: b64(data) } }),
  });
  if (!res.ok) throw new Error(`The onyx-1 RPC answered ${res.status}.`);
  const body = await res.json();
  const rb = body.result && body.result.response && body.result.response.ResponseBase;
  if (!rb) throw new Error('The onyx-1 RPC sent no answer.');
  if (rb.Error) throw new Error(rb.Log || 'The query failed.');
  return unb64(rb.Data);
}

async function chainStatus() {
  const res = await fetch(`${RPC}/status`);
  const s = (await res.json()).result.sync_info;
  return { height: Number(s.latest_block_height), time: Date.parse(s.latest_block_time) };
}

async function totals() {
  const out = await abci('vm/qeval', `${SB}.Totals()`);
  const [posted, pickedUp, reclaimed, swept] = [...out.matchAll(/\((\d+) int\)/g)].map((m) => Number(m[1]));
  return { posted, pickedUp, reclaimed, swept };
}

// The inbox page the realm renders for gnoweb, parsed back into postcards.
function unescapeMd(s) {
  return s
    .replace(/\\([\\`*_{}[\]()#+\-.!|>~<"'&$])/g, '$1')
    .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&amp;/g, '&');
}

const utcMinute = (s) => Date.parse(s.replace(' ', 'T') + ':00Z');

function parseInbox(md, to) {
  return md.split(/^### Postcard #/m).slice(1).map((part) => {
    const head = part.match(/^(\d+) from (realm )?`([^`]+)`/);
    const meta = part.match(/Posted (\S+ \S+) UTC · expires (\S+ \S+) UTC · stamp ≈ (\d+) bytes ≈ ([\d.]+) GNOT/);
    const state = (part.match(/^State: (.*)$/m) || [])[1] || '';
    const text = [...part.matchAll(/^> ?(.*?) *$/gm)].map((m) => unescapeMd(m[1])).join('\n');
    if (!head || !meta) return null;
    const expires = utcMinute(meta[2]);
    return {
      id: Number(head[1]), to, fromRealm: Boolean(head[2]), from: head[3], text,
      posted: utcMinute(meta[1]), expires,
      // the page shows minutes; the real expiry is up to 59 s later, so name the next minute
      opens: expires + GRACE_MS + 60000,
      bytes: Number(meta[3]), gnot: meta[4], state,
      sweepable: state === 'expired: anyone can sweep it',
      expired: state.startsWith('expired'),
    };
  }).filter(Boolean);
}

async function inbox(addr) {
  return parseInbox(await abci('vm/qrender', `${SB}:to/${addr}`), addr);
}

// ---- addresses ------------------------------------------------------------

const CHARSET = 'qpzry9x8gf2tvdw0s3jn54khce6mua7l';
function bech32Valid(s) {
  if (!/^g1[qpzry9x8gf2tvdw0s3jn54khce6mua7l]{38}$/.test(s)) return false;
  const gen = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3];
  let chk = 1;
  const values = [3, 0, 7, ...[...s.slice(2)].map((c) => CHARSET.indexOf(c))]; // hrp "g" expanded
  for (const v of values) {
    const top = chk >>> 25;
    chk = ((chk & 0x1ffffff) << 5) ^ v;
    for (let i = 0; i < 5; i++) if ((top >>> i) & 1) chk ^= gen[i];
  }
  return chk === 1;
}
const short = (a) => (a.length > 16 ? `${a.slice(0, 8)}…${a.slice(-5)}` : a);

// ---- commands -------------------------------------------------------------

const shq = (s) => (/^[A-Za-z0-9_.,:/=@+-]+$/.test(s) ? s : `'${s.replace(/'/g, `'\\''`)}'`);
function keyName() {
  const v = $('keyname').value.trim();
  return v ? shq(v) : '<your key>';
}
function command(func, args, signer) {
  const gas = GAS[func];
  return [
    'gnokey maketx call \\',
    `  -pkgpath ${SB} \\`,
    `  -func ${func} ${args.map((a) => `-args ${shq(String(a))}`).join(' ')} \\`,
    `  -gas-wanted ${gas} -gas-fee ${gas / 1000 + 1}ugnot \\`,
    `  -broadcast -chainid ${CHAIN} -remote ${RPC} \\`,
    `  ${signer || keyName()}`,
  ].join('\n');
}

// ---- time -----------------------------------------------------------------

const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
function when(ms) {
  const d = new Date(ms);
  const p = (n) => String(n).padStart(2, '0');
  return `${MONTHS[d.getUTCMonth()]} ${d.getUTCDate()}, ${p(d.getUTCHours())}:${p(d.getUTCMinutes())} UTC`;
}
function wait(ms) {
  if (ms <= 0) return 'now';
  const m = Math.ceil(ms / 60000);
  const d = Math.floor(m / 1440), hh = Math.floor((m % 1440) / 60), mm = m % 60;
  if (d) return `in ${d} d ${hh} h`;
  if (hh) return `in ${hh} h ${mm} min`;
  return `in ${mm} min`;
}

// ---- drawing --------------------------------------------------------------

// A perforated stamp: navy paper, red frame, the stamp's value in cream.
function stampEl(card) {
  const W = 118, H = 138, R = 5, STEP = 13;
  const holes = [];
  for (let x = 0; x <= W; x += W / Math.round(W / STEP)) holes.push([x, 0], [x, H]);
  for (let y = 0; y <= H; y += H / Math.round(H / STEP)) holes.push([0, y], [W, y]);
  const mid = `stamp-${card.to.slice(-6)}-${card.id}`;
  const art = svg('svg', { viewBox: `0 0 ${W} ${H}`, class: 'stamp-paper', 'aria-hidden': 'true' },
    svg('defs', {}, svg('mask', { id: mid },
      svg('rect', { width: W, height: H, fill: '#fff' }),
      holes.map(([cx, cy]) => svg('circle', { cx: cx.toFixed(1), cy: cy.toFixed(1), r: R, fill: '#000' })))),
    svg('rect', { width: W, height: H, fill: '#1B2230', mask: `url(#${mid})` }),
    svg('rect', { x: 11, y: 11, width: W - 22, height: H - 22, fill: 'none', stroke: '#D2452F', 'stroke-width': 2.5 }));
  return h('div', { class: 'stamp' }, art,
    h('span', { class: 'stamp-value' }, card.gnot, h('small', {}, 'GNOT')),
    h('span', { class: 'stamp-bytes' }, `${fmtInt(card.bytes)} bytes`));
}

// A round postmark with wavy cancellation lines, in red ink.
function postmarkEl(top, line1, line2) {
  const id = `pm-${Math.random().toString(36).slice(2, 8)}`;
  const waves = [0, 1, 2, 3, 4].map((i) => svg('path', {
    d: `M0 ${30 + i * 11} q 9 -6 18 0 t 18 0 t 18 0 t 18 0 t 18 0`, fill: 'none', stroke: 'currentColor', 'stroke-width': 2.2,
  }));
  return svg('svg', { viewBox: '0 0 200 110', class: 'postmark', 'aria-hidden': 'true' },
    svg('g', {}, waves),
    svg('g', { transform: 'translate(140 55)' },
      svg('circle', { r: 48, fill: 'none', stroke: 'currentColor', 'stroke-width': 3 }),
      svg('circle', { r: 31, fill: 'none', stroke: 'currentColor', 'stroke-width': 1.5 }),
      svg('defs', {}, svg('path', { id, d: 'M -39 0 A 39 39 0 0 1 39 0' })),
      svg('text', { class: 'pm-arc' }, svg('textPath', { href: `#${id}`, startOffset: '50%', 'text-anchor': 'middle' }, top)),
      svg('text', { class: 'pm-l1', y: -2, 'text-anchor': 'middle' }, line1),
      svg('text', { class: 'pm-l2', y: 15, 'text-anchor': 'middle' }, line2)));
}

function postcardEl(card, { hero = false, now } = {}) {
  const d = new Date(card.opens);
  const pmDate = `${d.getUTCDate()} ${MONTHS[d.getUTCMonth()].toUpperCase()}`;
  const hhmm = when(card.opens).slice(-9, -4);
  let mark = null;
  if (card.sweepable) mark = postmarkEl('ONYX-1  SWEEPABLE', pmDate, hhmm);
  else if (hero || card.expired) mark = postmarkEl('ONYX-1  OPENS', pmDate, hhmm);
  return h('article', { class: `postcard${hero ? ' postcard--hero' : ''}${card.sweepable ? ' is-open' : ''}` },
    h('div', { class: 'pc-message' },
      h('p', { class: 'pc-text' }, card.text),
      h('p', { class: 'pc-meta' }, `Postcard #${card.id}, posted ${when(card.posted)}`)),
    h('div', { class: 'pc-side' },
      h('div', { class: 'pc-franking' }, stampEl(card), mark),
      h('dl', { class: 'pc-address' },
        h('div', {}, h('dt', {}, 'To'), h('dd', {}, h('code', { title: card.to }, short(card.to)))),
        h('div', {}, h('dt', {}, 'From'), h('dd', {}, h('code', { title: card.from }, card.fromRealm ? card.from : short(card.from)))),
        h('div', {}, h('dt', {}, 'State'), h('dd', {}, stateText(card, now))))));
}

function stateText(card, now) {
  if (card.sweepable) return 'anyone may sweep it';
  if (!card.expired) return `waiting for the addressee until ${when(card.expires)}`;
  return `expired; anyone may sweep it ${wait(card.opens - now)}`;
}

// ---- page sections ---------------------------------------------------------

let heroCard = null;
let openCards = [];
let chainNow = Date.now();
let chainOffset = 0; // chain time minus local time
const nowOnChain = () => Date.now() + chainOffset;

function renderHeroCommand() {
  if (!heroCard) return;
  $('hero-cmd').textContent = command('Sweep', [heroCard.to, heroCard.id]);
}

function renderHero(cards) {
  const open = cards.filter((c) => c.sweepable);
  const later = cards.filter((c) => !c.sweepable).sort((a, b) => a.opens - b.opens);
  const hero = $('hero');
  hero.replaceChildren();
  if (open.length) {
    if (!heroCard || !open.some((c) => c.id === heroCard.id)) heroCard = open[Math.floor(Math.random() * open.length)];
  } else {
    heroCard = later[0] || null;
  }
  if (!heroCard) {
    hero.append(h('p', { class: 'empty' }, 'Every postcard in the open inboxes has been swept. Write one below, or open an inbox you know.'));
    $('hero-command').hidden = true;
    $('next').textContent = '';
    return;
  }
  hero.append(postcardEl(heroCard, { hero: true, now: nowOnChain() }));
  $('hero-command').hidden = false;
  renderHeroCommand();
  const others = open.length - (heroCard.sweepable ? 1 : 0);
  if (heroCard.sweepable) {
    $('hero-hint').textContent = `The output shows STORAGE REFUND of about ${fmtInt(Math.round(heroCard.bytes * 100))} ugnot and a negative TOTAL TX COST. ` +
      'If someone sweeps this postcard first, the chain refuses yours and charges only the fee: reload for another.';
  } else {
    $('hero-hint').textContent = `The chain refuses this command until ${when(heroCard.opens)}. Run it after that.`;
  }
  const parts = [];
  if (heroCard.sweepable) {
    if (others > 0) parts.push(`${others} more ${others === 1 ? 'postcard is' : 'postcards are'} open now.`);
    const next = later[0];
    if (next) parts.push(`The next one opens ${when(next.opens)}, ${wait(next.opens - nowOnChain())}.`);
  } else {
    const same = later.filter((c) => Math.abs(c.opens - heroCard.opens) < 3600e3).length;
    parts.push(`${same} ${same === 1 ? 'postcard opens' : 'postcards open'} ${wait(heroCard.opens - nowOnChain())}.`);
    const next = later.find((c) => c.opens >= heroCard.opens + 3600e3);
    if (next) parts.push(`After them, the next one opens ${when(next.opens)}.`);
  }
  $('next').textContent = parts.join(' ');
}

// A departures board: one row per day that has postcards, one column per two hours.
function renderTimeline(cards) {
  const tl = $('timeline');
  tl.replaceChildren();
  if (!cards.length) return;
  const now = nowOnChain();
  const DAY = 86400e3, SLOT = 2 * 3600e3;
  const days = new Map();
  for (const c of cards) {
    const day = Math.floor(c.opens / DAY) * DAY;
    if (!days.has(day)) days.set(day, Array.from({ length: 12 }, () => []));
    days.get(day)[Math.floor((c.opens - day) / SLOT)].push(c);
  }
  const head = h('div', { class: 'board-row board-head', 'aria-hidden': 'true' }, h('span', {}, 'UTC'),
    Array.from({ length: 12 }, (_, i) => h('span', {}, String(i * 2).padStart(2, '0'))));
  const rows = [...days.keys()].sort((a, b) => a - b).map((day) => {
    const d = new Date(day);
    return h('div', { class: 'board-row' }, h('span', { class: 'board-day' }, `${MONTHS[d.getUTCMonth()]} ${d.getUTCDate()}`),
      days.get(day).map((slot, i) => {
        const t0 = day + i * SLOT;
        const isNow = now >= t0 && now < t0 + SLOT;
        if (!slot.length) return h('span', { class: `board-cell${isNow ? ' is-now' : ''}` });
        const open = slot.filter((c) => c.sweepable).length;
        const label = slot.map((c) => `#${c.id} ${c.sweepable ? 'open now' : `opens ${when(c.opens)}`}`).join(', ');
        return h('span', { class: `board-cell has-card${open ? ' is-open' : ''}${isNow ? ' is-now' : ''}`, title: label },
          h('span', { class: 'board-mark' }), slot.length > 1 ? h('b', {}, String(slot.length)) : null);
      }));
  });
  tl.append(head, ...rows);
  tl.setAttribute('aria-label', `${cards.filter((c) => c.sweepable).length} postcards open now, ${cards.filter((c) => !c.sweepable).length} opening later, from ${when(Math.min(...cards.map((c) => c.opens)))} to ${when(Math.max(...cards.map((c) => c.opens)))}.`);
}

function renderInboxList(byInbox) {
  $('inboxes').replaceChildren(...OPEN_INBOXES.map(({ addr, why }) => {
    const cards = byInbox.get(addr) || [];
    const open = cards.filter((c) => c.sweepable).length;
    return h('li', {},
      h('a', { href: `#inbox=${addr}`, onclick: (e) => { e.preventDefault(); openInbox(addr); } }, h('code', {}, addr)),
      h('span', {}, ` ${cards.length} waiting, ${open} open now. Nobody holds a key for it: ${why}.`));
  }));
}

async function loadOpenInboxes() {
  const lists = await Promise.all(OPEN_INBOXES.map(({ addr }) => inbox(addr).catch(() => [])));
  const byInbox = new Map(OPEN_INBOXES.map(({ addr }, i) => [addr, lists[i]]));
  openCards = lists.flat();
  renderHero(openCards);
  renderTimeline(openCards);
  renderInboxList(byInbox);
}

async function loadHeader() {
  try {
    const st = await chainStatus();
    chainOffset = st.time - Date.now();
    chainNow = st.time;
    $('chain').replaceChildren('Live on ', h('strong', {}, CHAIN), `, block ${fmtInt(st.height)}`);
  } catch {
    $('chain').textContent = 'The onyx-1 RPC is not answering; numbers below may be missing.';
  }
  try {
    const t = await totals();
    const waiting = t.posted - t.pickedUp - t.reclaimed - t.swept;
    $('totals').replaceChildren(
      h('strong', {}, fmtInt(waiting)), ` postcards are waiting on chain. Of ${fmtInt(t.posted)} posted so far, `,
      h('strong', {}, fmtInt(t.pickedUp)), ' were picked up by their addressee, ',
      h('strong', {}, fmtInt(t.reclaimed)), ' taken back by the sender and ',
      h('strong', {}, fmtInt(t.swept)), ' swept.');
  } catch (e) {
    $('totals').textContent = `Could not read the realm: ${e.message}`;
  }
}

// ---- inbox lookup ------------------------------------------------------------

function actionsFor(card) {
  const acts = [];
  const act = (label, who, func, args, signer) => acts.push({ label, who, func, args, cmd: command(func, args, signer) });
  if (!card.sweepable) act('Pick up', 'the addressee', 'PickUp', [card.id], '<addressee key>');
  if (card.expired && !card.sweepable && !card.fromRealm) act('Take back', 'the sender', 'Reclaim', [card.to, card.id], '<sender key>');
  if (card.sweepable) act('Sweep', 'anyone', 'Sweep', [card.to, card.id]);
  return acts;
}

async function openInbox(addr) {
  const err = $('lookup-error');
  const out = $('inbox');
  $('lookup-addr').value = addr;
  err.textContent = '';
  if (!bech32Valid(addr)) {
    err.textContent = 'That is not a gno.land address: it should start with g1 and have 40 characters.';
    return;
  }
  history.replaceState(null, '', `#inbox=${addr}`);
  out.replaceChildren(h('p', { class: 'empty' }, 'Reading the inbox…'));
  let cards;
  try {
    cards = await inbox(addr);
  } catch (e) {
    out.replaceChildren(h('p', { class: 'empty' }, `Could not read the inbox: ${e.message}`));
    return;
  }
  const now = nowOnChain();
  out.replaceChildren(
    h('p', { class: 'inbox-head' },
      cards.length ? `${cards.length} ${cards.length === 1 ? 'postcard is' : 'postcards are'} waiting for ` : 'No postcards are waiting for ',
      h('code', {}, addr), '. ', h('a', { href: `${WEB}:to/${addr}` }, 'Same inbox on gnoweb'), '.'),
    // the postcard an Adena action just deleted is gone from the list: keep its receipt here
    ...(receipt && receipt.to === addr ? [h('p', { class: 'receipt', 'aria-live': 'polite' }, receipt.text)] : []),
    ...cards.map((card) => {
      const acts = actionsFor(card);
      const pre = h('pre', { tabindex: 0 });
      const copyBtn = h('button', { type: 'button', class: 'copy', hidden: true, onclick: () => copy(pre, copyBtn) }, 'Copy command');
      const note = h('p', { class: 'hint', 'aria-live': 'polite' });
      return h('div', { class: 'inbox-item' }, postcardEl(card, { now }),
        h('div', { class: 'actions' },
          acts.map((a) => h('button', {
            type: 'button', class: 'ghost',
            onclick: () => { pre.textContent = a.cmd; copyBtn.hidden = false; },
          }, `${a.label} (${a.who})`)),
          ADENA ? acts.map((a) => h('button', {
            type: 'button', class: 'primary',
            onclick: (e) => adenaAct(a.func, a.args, card, (m) => { note.textContent = m; }, e.currentTarget),
          }, `${a.label} with Adena`)) : null,
          copyBtn),
        pre, note);
    }));
}

// ---- compose -----------------------------------------------------------------

function renderCompose() {
  const to = $('to').value.trim();
  const text = $('text').value;
  const ttl = $('ttl').value;
  const n = enc.encode(text).length;
  $('bytes').textContent = `${n} of 280 bytes`;
  $('bytes').classList.toggle('over', n > 280 || n === 0);
  const toOk = bech32Valid(to);
  $('to-error').textContent = to && !toOk ? 'That is not a gno.land address yet: g1 followed by 38 characters.' : '';
  const bytes = Math.round(2171 + (Math.max(n, 1) - 1) * (283 / 279));
  $('estimate').textContent = n > 0 && n <= 280
    ? `This postcard locks about ${fmtInt(bytes)} bytes, ≈ ${(bytes / 10000).toFixed(3)} GNOT, from you until someone deletes it.`
    : 'A message is 1 to 280 bytes.';
  $('compose-cmd').textContent = command('Post', [toOk ? to : '<addressee>', text || '<message>', ttl]);
}

// ---- Adena (on by default since an Adena-signed Sweep settled on onyx-1: receipt 21; ?noadena hides it) ----

const ADENA = !new URLSearchParams(location.search).has('noadena');

// Asks Adena to sign one call. Returns the transaction hash.
async function adenaCall(func, args, say) {
  const a = window.adena;
  if (!a) throw new Error('Adena is not installed in this browser');
  say('Waiting for Adena…');
  // A locked Adena holds every request until its password is typed, with no word to the page.
  const pre = await a.GetAccount().catch(() => null);
  if (pre && pre.type === 'WALLET_LOCKED') {
    say('Adena is locked: unlock it with your password (open Adena from the browser toolbar if no window came up). This goes on by itself once it is unlocked.');
  }
  await a.AddEstablish('Stampback post office');
  let sw = await a.SwitchNetwork(CHAIN);
  if (sw && sw.type === 'UNADDED_NETWORK') {
    await a.AddNetwork({ chainId: CHAIN, chainName: 'Gno.land onyx-1', rpcUrl: RPC });
    sw = await a.SwitchNetwork(CHAIN);
  }
  const acc = await a.GetAccount();
  const caller = acc && acc.data && acc.data.address;
  if (!caller) throw new Error('Adena did not share an account');
  return { caller, send: async () => {
    say('Confirm the transaction in Adena…');
    const res = await a.DoContract({
      messages: [{ type: '/vm.m_call', value: { caller, send: '', pkg_path: SB, func, args: args.map(String) } }],
      gasFee: GAS[func] / 1000 + 1, gasWanted: GAS[func], memo: '',
    });
    console.log('[stampback] Adena DoContract', func, args, res);
    if (!res || res.status !== 'success') throw new Error((res && (res.message || res.type)) || 'Adena did not send the transaction');
    return (res.data && res.data.hash) || 'sent';
  } };
}

const DONE = { Sweep: 'Swept', PickUp: 'Picked up', Reclaim: 'Took back' };
let receipt = null; // the last Adena action, shown above its inbox after the list reloads

// The button stays disabled until Adena answers, so a second click cannot send a second transaction.
async function adenaAct(func, args, card, say, btn) {
  if (btn) btn.disabled = true;
  try {
    const { caller, send } = await adenaCall(func, args, say);
    if (func === 'PickUp' && caller !== card.to) {
      say(`Adena's account is ${short(caller)}; only ${short(card.to)} can pick this postcard up.`);
      return;
    }
    const hash = await send();
    receipt = {
      to: card.to,
      text: `${DONE[func]} postcard #${card.id}: transaction ${hash}. Adena's activity list shows the fee; ` +
        `your balance rises by the refunded deposit, about ${(card.bytes / 10000).toFixed(3)} GNOT.`,
    };
    say(receipt.text);
    setTimeout(() => { refresh(); openInbox(card.to); }, 6000);
  } catch (e) {
    say(`Adena: ${e.message || e}. The command does the same thing.`);
  } finally {
    if (btn) btn.disabled = false;
  }
}

async function adenaSweep(e) {
  const say = (m) => { $('adena-status').textContent = m; };
  if (!heroCard || !heroCard.sweepable) { say('This postcard is not open yet.'); return; }
  await adenaAct('Sweep', [heroCard.to, heroCard.id], heroCard, say, e.currentTarget);
}

// ---- wiring ------------------------------------------------------------------

async function copy(pre, btn) {
  try {
    await navigator.clipboard.writeText(pre.textContent);
    btn.textContent = 'Copied';
  } catch {
    const r = document.createRange(); r.selectNodeContents(pre);
    const s = getSelection(); s.removeAllRanges(); s.addRange(r);
    btn.textContent = 'Selected: press Ctrl+C';
  }
  setTimeout(() => { btn.textContent = 'Copy command'; }, 2000);
}

async function refresh() {
  await loadHeader();
  await loadOpenInboxes();
}

document.addEventListener('DOMContentLoaded', () => {
  const saved = localStorage.getItem('stampback-key');
  if (saved) $('keyname').value = saved;
  $('keyname').addEventListener('input', () => {
    localStorage.setItem('stampback-key', $('keyname').value.trim());
    renderHeroCommand();
  });
  document.querySelectorAll('button[data-copy]').forEach((btn) => {
    btn.addEventListener('click', () => copy($(btn.dataset.copy), btn));
  });
  $('lookup-form').addEventListener('submit', (e) => { e.preventDefault(); openInbox($('lookup-addr').value.trim()); });
  ['to', 'text', 'ttl'].forEach((id) => $(id).addEventListener('input', renderCompose));
  renderCompose();
  if (ADENA) {
    $('hero-adena').hidden = false;
    $('adena-sweep').addEventListener('click', adenaSweep);
  }
  refresh();
  const m = location.hash.match(/^#inbox=(g1[0-9a-z]{38})$/);
  if (m) openInbox(m[1]);
  // keep countdowns honest without hammering the RPC
  setInterval(refresh, 120000);
});
