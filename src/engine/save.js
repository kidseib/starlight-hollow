// The primary key stays compatible with earlier adventures. Keep the previous
// readable checkpoint separately so interrupted/corrupt writes are recoverable,
// and verify every write by reading it back: a WebView under storage pressure
// can accept setItem and keep the old value, which used to look like success.
import { sanitizeReport, sanitizeDifficulty } from '../game/progress.js';
import { sanitizeSecrets, sanitizeGates } from '../game/secrets.js';
import { sanitizeBundles, sanitizeGifts, arborStage, wishCount } from '../game/gifts.js';
import { sanitizeHollowLoot } from '../game/hollow.js';
import { sanitizePuzzles } from '../game/worldPuzzles.js';

const KEY = 'starlight-hollow-save-v1';
const BACKUP = `${KEY}-backup`;
const EXPORT_PREFIX = 'SH1';
const record = (x) => x !== null && typeof x === 'object' && !Array.isArray(x);
const ids = (x) => Array.isArray(x) ? [...new Set(x.filter(v => typeof v === 'string'))] : [];

function read(name) {
  try { return localStorage.getItem(name); } catch { return null; }
}

function store(name, value) {
  try { localStorage.setItem(name, value); return true; } catch { return false; }
}

function decode(raw) {
  try {
    const s = JSON.parse(raw);
    if (!record(s) || !['sparkles', 'solved', 'stars', 'visited', 'scanned', 'ended'].some(k => Object.hasOwn(s, k))) return null;
    return {
      sparkles: Number.isSafeInteger(s.sparkles) && s.sparkles >= 0 ? s.sparkles : 0,
      stars: Object.fromEntries(Object.entries(record(s.stars) ? s.stars : {}).filter(([, v]) => v === true)),
      solved: ids(s.solved), scanned: ids(s.scanned), visited: ids(s.visited), upgrades: ids(s.upgrades),
      shards: ids(s.shards), placed: ids(s.placed),
      learning: sanitizeReport(s.learning), difficulty: sanitizeDifficulty(s.difficulty),
      secrets: sanitizeSecrets(s.secrets), gates: sanitizeGates(s.gates), grotto: s.grotto === true,
      hollow: s.hollow === true, hollowLoot: sanitizeHollowLoot(s.hollowLoot),
      puzzles: sanitizePuzzles(s.puzzles),
      bundles: sanitizeBundles(s.bundles), gifts: sanitizeGifts(s.gifts),
      arbor: arborStage(s.arbor), wishes: wishCount(s.wishes),
      ended: s.ended === true, zone: typeof s.zone === 'string' ? s.zone : 'meadow',
    };
  } catch { return null; }
}

export function loadSave() {
  try { return decode(localStorage.getItem(KEY)) ?? decode(localStorage.getItem(BACKUP)); }
  catch { return null; }
}

export function writeSave(data) {
  const previous = read(KEY);
  try {
    const json = JSON.stringify(data);
    if (decode(previous)) store(BACKUP, previous);
    localStorage.setItem(KEY, json);
    // Trust the write only if the bytes are really there and still decode.
    if (read(KEY) !== json) throw new Error('write was not persisted');
    return true;
  } catch {
    // A refused or silent write must never destroy the last good save.
    if (!decode(read(KEY)) && previous !== null) store(KEY, previous);
    return false;
  }
}

export function clearSave() {
  try { localStorage.removeItem(BACKUP); localStorage.removeItem(KEY); } catch { /* unavailable */ }
}

// ---- portable save -------------------------------------------------------
// A grown-up can copy one short line out of the pause screen and restore it on
// another device. The digest catches a truncated or hand-edited paste, and the
// importer still sanitises every field, so a forged code cannot invent progress.

function digest(text) {
  let hash = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    hash ^= text.charCodeAt(i);
    hash = Math.imul(hash, 0x01000193) >>> 0;
  }
  return hash.toString(16).padStart(8, '0');
}

function encode(text) {
  const bytes = new TextEncoder().encode(text);
  let binary = '';
  for (let i = 0; i < bytes.length; i += 0x8000) {
    binary += String.fromCharCode(...bytes.subarray(i, i + 0x8000));
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function decodeText(text) {
  const base64 = text.replace(/-/g, '+').replace(/_/g, '/');
  const padded = base64 + '='.repeat((4 - (base64.length % 4)) % 4);
  const binary = atob(padded);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) bytes[i] = binary.charCodeAt(i);
  return new TextDecoder().decode(bytes);
}

export function exportSave(data) {
  const json = JSON.stringify(data ?? {});
  return `${EXPORT_PREFIX}.${digest(json)}.${encode(json)}`;
}

export function importSave(text) {
  if (typeof text !== 'string') return null;
  const match = /^SH1\.([0-9a-f]{8})\.([A-Za-z0-9_-]+)$/.exec(text.trim());
  if (!match) return null;
  let json;
  try { json = decodeText(match[2]); } catch { return null; }
  if (digest(json) !== match[1]) return null;
  return decode(json);
}
