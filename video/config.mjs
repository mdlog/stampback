// Paths, keys and addresses the video pipeline shares. Keys live outside the repository (KEYHOME, PW); nothing
// secret is ever printed: the password goes to gnokey on stdin from a file, and the shown command says so.

import { dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

export const VIDEO = `${dirname(fileURLToPath(import.meta.url))}/`;
export const ROOT = `${VIDEO}../`;
export const OUT = `${VIDEO}out/`;
export const CHROME = process.env.CHROME ?? '/usr/bin/google-chrome';

export const GNOKEY = `${ROOT}.tools/bin/gnokey`;
export const KEYHOME = process.env.KEYHOME ?? `${ROOT}../.keys`;
export const PW = process.env.PW ?? `${ROOT}../.secrets/keybase-password`;
export const RPC = 'https://rpc.onyx.testnets.gno.land:443';
export const WEB = 'https://onyx.testnets.gno.land';
export const INDEXER = 'https://indexer.onyx.testnets.gno.land/graphql/query';

export const NS = 'g107eem5jpqrklstpwgdhn5mh0acp67zd49h3vfx';
export const SB = `gno.land/r/${NS}/stampback/v1`;
export const SHOP = `gno.land/r/${NS}/stampback/shop`;
export const THIEF = 'gno.land/r/g12mw6eqp268ez744vvj4cx4dp7pevflsnnvlgyk/thief';
export const REPO = 'https://github.com/mdlog/stampback';

/** Who does what on camera (gnokey key names in KEYHOME and their addresses). */
export const CAST = {
  sender: { key: 'deployer', addr: NS },
  addressee: { key: 'reader', addr: 'g1fh5th59uug9exvnkt55754w8e8ushckaxgewz0' },
  stranger: { key: 'intruder', addr: 'g12mw6eqp268ez744vvj4cx4dp7pevflsnnvlgyk' },
};

export const page = (path = '') => `${WEB}/r/${NS}/stampback/v1${path ? `:${path}` : ''}`;
export const shopPage = () => `${WEB}/r/${NS}/stampback/shop`;
/** 'g1fh5th59uug9exvnkt55754w8e8ushckaxgewz0' -> 'g1fh5t…gewz0' */
export const short = (a) => `${a.slice(0, 5)}…${a.slice(-5)}`;
