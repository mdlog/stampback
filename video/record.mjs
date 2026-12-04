// Films every beat as timestamped JPEG frames from Chrome's screencast (adapted from saydo/video/record.mjs).
//
// Off camera, before a beat's clip starts, its `prepare` runs: for an on-chain beat that is the real gnokey call on
// onyx-1, whose verbatim output becomes the terminal shot and whose receipt (height, hash, storage figures) goes to
// out/receipts.json. A beat refuses to film when the chain answered differently from what its narration says.
// Then the clip starts (t0); every action fires when the narration reaches its anchor phrase; the clip holds
// max(narration + tail + hold, minMs). Writes out/timeline.json for captions.py / build.py, with what was readable
// on screen at each action (for verify.sh).
//
//   node video/record.mjs --probe      every page, overlay and anchor resolves; no transactions, films nothing
//   node video/record.mjs [beat ...]   film every beat, or only the named ones (the timeline keeps the others)

import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { chromium } from 'playwright-core';
import { beats } from './beats.mjs';
import { CHROME, OUT } from './config.mjs';
import { APP_INIT } from './scenes.mjs';

const TAIL_MS = 800;
const VIEW = { width: 1920, height: 1080 };
/** gnoweb pages are filmed at this zoom (the viewport stays 1920x1080 at DSF 1). */
const ZOOM = 1.25;
/** Never film these. */
const REFUSE = ['500 Internal', '404 Not Found', 'Bad Request', 'panic:', 'could not load'];

const args = process.argv.slice(2);
const probe = args.includes('--probe');
const only = args.filter((a) => !a.startsWith('--'));
const take = JSON.parse(readFileSync(`${OUT}take.json`, 'utf8'));
const all = beats(take);
const list = all.filter((b) => only.length === 0 || only.includes(b.id));

const norm = (w) => w.toLowerCase().replace(/[^a-z0-9]/g, '');
/** Milliseconds into the narration where `phrase` starts ("$end": where the narration ends). */
function anchor(words, phrase) {
  if (phrase === '$end') return words.tokens.at(-1).e * 1000;
  const want = phrase.split(/\s+/).map(norm).filter(Boolean);
  const have = words.tokens.map((t) => norm(t.w));
  for (let i = 0; i + want.length <= have.length; i++) if (want.every((w, k) => have[i + k] === w)) return words.tokens[i].s * 1000;
  throw new Error(`anchor "${phrase}" is not in the narration`);
}
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const ZOOM_INIT = `(() => {
  if (location.hostname !== 'onyx.testnets.gno.land') return;
  const st = document.createElement('style'); st.textContent = 'body{zoom:${ZOOM}}';
  const add = () => (document.head || document.documentElement).appendChild(st);
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', add); else add();
})();`;

async function settle(page, ready) {
  try {
    await page.locator(ready).first().waitFor({ state: 'attached', timeout: 20_000 });
  } catch {
    await page.reload({ waitUntil: 'load' });
    await page.locator(ready).first().waitFor({ state: 'attached', timeout: 20_000 });
  }
  await page.evaluate(() => document.fonts.ready);
  const text = await page.evaluate(() => document.body.innerText);
  const bad = REFUSE.find((x) => text.includes(x));
  if (bad) throw new Error(`"${bad}" is on ${page.url()}`);
}

// ── on-screen actions ───────────────────────────────────────────────────────────────────────────────────────────
function helpers(page, b, st) {
  const v = (fn, ...a) => page.evaluate(([fn, a]) => window.__v[fn](...a), [fn, a]);
  const s = async (fn, ...a) => {
    const f = page.frame({ name: '__ov' });
    if (!f) throw new Error(`no overlay for S.${fn}`);
    return f.evaluate(([fn, a]) => window.S[fn](...a), [fn, a]);
  };
  const h = {
    page,
    v,
    s,
    st,
    label: (items) => v('label', items),
    unlabel: () => v('label', []),
    lower: (t, sub, tone) => v('lower', t, sub, tone ?? ''),
    unlower: () => v('unlower'),
    overlay: (html) => v('overlay', html),
    unoverlay: () => v('unoverlay'),
    /** Navigate on camera (a person clicking a link): the overlay and labels go with the old page. */
    async goto(url, ready, chip) {
      await page.goto(url, { waitUntil: 'load', timeout: 45_000 });
      await settle(page, ready);
      if (chip !== undefined) h.chip(chip);
    },
    async reload(ready) {
      await page.reload({ waitUntil: 'load' });
      await settle(page, ready);
    },
    async hl(sel, keep = false) {
      const loc = page.locator(sel).first();
      await loc.waitFor({ state: 'attached', timeout: 8000 });
      await loc.evaluate((el, keep) => window.__v.hl(el, keep), keep);
    },
    async hlText(text, keep = false) {
      const loc = page.getByText(text, { exact: false }).first();
      await loc.waitFor({ state: 'attached', timeout: 8000 });
      await loc.evaluate((el, keep) => window.__v.hl(el, keep), keep);
    },
    unhl: () => v('unhl'),
    /** Smooth-scrolls the first element matching sel (or containing text) to `block`. */
    async scrollTo(sel, { text, block = 'start', ms = 900, pad = 90 } = {}) {
      const loc = text ? page.locator(sel, { hasText: text }).first() : page.locator(sel).first();
      await loc.waitFor({ state: 'attached', timeout: 8000 });
      await loc.evaluate((el, [block, pad]) => {
        const r = el.getBoundingClientRect();
        const z = parseFloat(getComputedStyle(document.body).zoom) || 1;
        const y = block === 'center' ? window.scrollY + (r.top + r.height / 2) * z - innerHeight / 2 : window.scrollY + r.top * z - pad;
        window.scrollTo({ top: Math.max(0, y), behavior: 'smooth' });
      }, [block, pad]);
      await page.waitForTimeout(ms);
    },
    scrollTop: async () => { await page.evaluate(() => window.scrollTo({ top: 0, behavior: 'smooth' })); await page.waitForTimeout(700); },
    chip: (text) => st.chips.push({ t: Date.now() - st.t0, text }),
  };
  return h;
}

/** What a viewer can read on screen now: the overlay (it covers the page) or the page's visible text, plus labels. */
async function screenText(page) {
  const host = await page.evaluate(() => {
    const out = [];
    for (const id of ['__labels', '__lower']) {
      const e = document.getElementById(id);
      if (e && e.textContent.trim()) out.push(e.textContent);
    }
    if (document.getElementById('__ov')) return { covered: true, out };
    const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
    for (let n; (n = walker.nextNode()); ) {
      const t = n.textContent.trim();
      const el = n.parentElement;
      if (!t || !el) continue;
      const r = el.getBoundingClientRect();
      const z = parseFloat(getComputedStyle(document.body).zoom) || 1;
      if (!r.width || !r.height || r.bottom * z < 0 || r.top * z > innerHeight) continue;
      const cs = getComputedStyle(el);
      if (cs.visibility === 'hidden' || cs.display === 'none') continue;
      out.push(t);
    }
    return { covered: false, out };
  });
  let ov = '';
  const f = page.frame({ name: '__ov' });
  if (host.covered && f) ov = await f.evaluate(() => (window.S ? window.S.text() : document.body.innerText));
  return [...host.out, ov].filter(Boolean).join('\n');
}

/** Records the page's screencast into dir: one JPEG per frame plus frames.json with each frame's epoch time (s). */
async function screencast(page, dir) {
  rmSync(dir, { recursive: true, force: true });
  mkdirSync(dir, { recursive: true });
  const cdp = await page.context().newCDPSession(page);
  const frames = [];
  cdp.on('Page.screencastFrame', ({ data, metadata, sessionId }) => {
    const name = `${String(frames.length).padStart(5, '0')}.jpg`;
    writeFileSync(`${dir}/${name}`, Buffer.from(data, 'base64'));
    frames.push({ name, t: metadata.timestamp });
    cdp.send('Page.screencastFrameAck', { sessionId }).catch(() => {});
  });
  await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 92, maxWidth: VIEW.width, maxHeight: VIEW.height, everyNthFrame: 1 });
  return async () => {
    await cdp.send('Page.stopScreencast').catch(() => {});
    writeFileSync(`${dir}/frames.json`, JSON.stringify(frames));
    return frames.length;
  };
}

const receiptsPath = `${OUT}receipts.json`;
const receipts = existsSync(receiptsPath) ? JSON.parse(readFileSync(receiptsPath, 'utf8')) : {};

async function film(browser, b) {
  const words = JSON.parse(readFileSync(`${OUT}tts/${b.id}.json`, 'utf8'));
  const narrMs = words.duration * 1000;
  let durMs = Math.round(Math.max(narrMs + (b.tailMs ?? TAIL_MS) + (b.holdAfterMs ?? 0), b.minMs));
  const dir = `${OUT}clips/${b.id}`;

  // Off camera: the beat's own transaction(s), checked against what the narration will say.
  if (b.prepare && !probe) {
    const r = await b.prepare();
    if (r) {
      receipts[b.id] = { ...r, at: new Date().toISOString() };
      writeFileSync(receiptsPath, JSON.stringify(receipts, null, 1));
    }
  } else if (b.prepare && probe && b.probe) await b.probe();

  // bypassCSP: gnoweb and GitHub allow only their own styles and scripts; the filming layer (zoom, highlights, labels,
  // terminal overlay) is injected by this recorder and is not part of either site.
  const ctx = await browser.newContext({ viewport: VIEW, deviceScaleFactor: 1, bypassCSP: true });
  await ctx.addInitScript(APP_INIT);
  await ctx.addInitScript(ZOOM_INIT);
  const page = await ctx.newPage();
  const errors = [];
  page.on('pageerror', (e) => errors.push(e.message));

  if (b.open?.url) {
    await page.goto(b.open.url, { waitUntil: 'load', timeout: 45_000 });
    await settle(page, b.open.ready ?? 'main');
    await page.waitForTimeout(600);
  } else {
    await page.setContent(b.open?.html ?? '<!doctype html><html><body style="margin:0;background:#0b0e13"></body></html>', { waitUntil: 'load' });
    await page.evaluate(() => document.fonts.ready);
  }
  const overlay = typeof b.overlay === 'function' ? b.overlay() : b.overlay;
  if (overlay) await page.evaluate((html) => window.__v.overlay(html), overlay);

  const st = { t0: 0, chips: b.chip != null ? [{ t: 0, text: b.chip }] : [], anchor: (p) => anchor(words, p) };
  const h = helpers(page, b, st);
  if (b.before) await b.before(h);
  const plan = b.actions.map((a) => ({ ...a, atMs: anchor(words, a.at) + (a.offsetMs ?? 0) }));
  const stop = probe ? null : await screencast(page, dir);
  await page.waitForTimeout(250);

  st.t0 = Date.now();
  const seen = [{ t: 0, text: await screenText(page) }];
  for (const a of plan) {
    if (!probe) {
      const wait = st.t0 + a.atMs - Date.now();
      if (wait > 0) await page.waitForTimeout(wait);
      const late = Date.now() - (st.t0 + a.atMs);
      if (late > 700) console.warn(`  ${b.id}: "${a.at}" started ${late} ms late`);
    }
    try {
      if (process.env.VIDEO_DEBUG) console.log(`    ${b.id} @ ${a.at} (${Math.round(a.atMs)} ms)`);
      await a.do(h);
    } catch (e) {
      throw new Error(`${b.id} @ "${a.at}": ${e.message.split('\n')[0]}`);
    }
    seen.push({ t: Date.now() - st.t0, text: await screenText(page) });
  }
  if (!probe) {
    durMs = Math.max(durMs, Date.now() - st.t0 + 400);
    const rest = st.t0 + durMs - Date.now();
    if (rest > 0) await page.waitForTimeout(rest);
  }
  seen.push({ t: Date.now() - st.t0, text: await screenText(page) });
  if (errors.length) console.warn(`  ${b.id}: page errors ${JSON.stringify(errors).slice(0, 300)}`);
  const frames = probe ? 0 : await stop();
  await ctx.close();
  if (probe) return { id: b.id, seen };
  if (frames < 1) throw new Error(`${b.id}: no frames captured`);
  return { id: b.id, dir, t0: st.t0 / 1000, durMs, frames, chapter: b.chapter, chips: st.chips, seen };
}

mkdirSync(`${OUT}clips`, { recursive: true });
const browser = await chromium.launch({ executablePath: CHROME, args: ['--no-sandbox'] });
const timelinePath = `${OUT}timeline.json`;
const timeline = existsSync(timelinePath) && only.length ? JSON.parse(readFileSync(timelinePath, 'utf8')) : [];
function saveTimeline() {
  const order = all.map((b) => b.id);
  const kept = timeline.filter((c) => order.includes(c.id));
  kept.sort((a, b) => order.indexOf(a.id) - order.indexOf(b.id));
  writeFileSync(timelinePath, JSON.stringify(kept, null, 1));
}
try {
  for (const b of list) {
    const t = Date.now();
    const clip = await film(browser, b);
    console.log(`${probe ? 'probe ok' : 'filmed  '} ${b.id.padEnd(10)} ${clip.durMs ? `${(clip.durMs / 1000).toFixed(1)}s` : ''} (${((Date.now() - t) / 1000).toFixed(1)}s)`);
    if (!probe) {
      const i = timeline.findIndex((c) => c.id === clip.id);
      if (i >= 0) timeline[i] = clip;
      else timeline.push(clip);
      saveTimeline();
    }
  }
} finally {
  await browser.close();
}
