#!/usr/bin/env node
// Compile the game's whole spoken surface into one deterministic script.
//
// The 24 hand-authored lines in `src/dialogue.js` are only the beginning: most
// of what a child hears is data (station prompts, puzzle instructions, gift
// chatter, secret reveals, market lines) or a small template over that data
// ("Follow Pip to Moss Gate. ..."). This module walks the real content modules
// and produces every sentence the game can say, so the bake never guesses and
// the coverage test can prove nothing is missing.
//
//   import { buildScript } from './scripts/voice-script.mjs'
//   node scripts/voice-script.mjs --write     # regenerate src/spoken-lines.js
//   node scripts/voice-script.mjs             # print what it found
//
// Numbers are banked from the data, not paraphrased: every sparkle shortfall up
// to the priciest gift is its own sentence, so a child hears the true count.
//
// A family that genuinely cannot be baked is listed in KNOWN_GAPS and reported,
// never silently left on device TTS.

import { createHash } from 'node:crypto';
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import * as content from '../src/content.js';
import { SECRETS } from '../src/game/secrets.js';
import { WORLD_PUZZLES, successLine, wrongLine } from '../src/game/worldPuzzles.js';
import { SIGHT_WORDS } from '../src/game/lesson.js';
import { HOLLOW, HOLLOW_LOOT, HOLLOW_GATES } from '../src/game/hollow.js';
import { SHOP_ITEMS, COIN_VALUES, priceLine, payLine, coinValueLine, changeLine } from '../src/game/shop.js';
import { ORNAMENTS } from '../src/game/workshop.js';
import { CURIO_LINES, stoneFact } from '../src/game/curios.js';
import { CALL_SITE_LINES } from '../src/voice-lines.js';
import { PHONEMES, BLEND_WORDS } from '../src/game/phonics.js';
import { NUMBER_WORDS } from '../src/game/numbers.js';
import { MEASURE_PLANKS, plankLine } from '../src/game/measure.js';
import {
  GIFT_LINES, GIFT_FULL, GIFT_EMPTY, BASKET_HINT, ARBOR_LINES, ARBOR_EMPTY,
  ARBOR_MAX, moonPhase,
} from '../src/game/gifts.js';

const ROOT = new URL('..', import.meta.url);
const COMPILED = new URL('src/spoken-lines.js', ROOT);

/**
 * `src/dialogue.js` imports the compiled file this module writes, so that file
 * has to exist before the import runs — otherwise a fresh checkout would
 * deadlock on its own build artifact. A one-line placeholder is created on
 * demand and replaced by `--write` a moment later.
 */
async function curatedLines() {
  if (!existsSync(COMPILED)) {
    writeFileSync(COMPILED, '// Placeholder: written by scripts/voice-script.mjs.\nexport const SPOKEN = [];\n');
  }
  const { CURATED } = await import('../src/dialogue.js');
  return CURATED;
}

// One voice per character. Pip is the guide; the narrator carries lore; Momo
// runs the market and the garden; creatures have their own bright visitor.
export const VOICE_OF = {
  pip: 'pip',
  narrator: 'narrator',
  momo: 'momo',
  creature: 'creature',
};

/**
 * Speech families that this build cannot bake. Each entry must say why.
 * Nothing goes here to hide a gap: the coverage test asserts this list is what
 * the game actually falls back on.
 */
export const KNOWN_GAPS = [
  {
    family: 'player-name',
    why: 'The game never speaks a child\'s own name (there are no accounts and no name entry), so there is nothing to bake. Every other number a child hears — a shortfall, a price, a count — is a baked sentence.',
  },
];

const normalise = (text) => String(text)
  .replace(/[\u2018\u2019]/g, "'")
  .replace(/[\u201C\u201D]/g, '"')
  .replace(/\s+/g, ' ')
  .trim();

const hashOf = (text) => createHash('sha1').update(normalise(text).toLowerCase()).digest('hex').slice(0, 8);

/** True for a sentence worth speaking (not an id, a colour, a glyph). */
export function speakable(value) {
  if (typeof value !== 'string') return false;
  const text = value.trim();
  if (text.length < 6) return false;
  if (!/\s/.test(text)) return false;              // "moss" is a pad, not a line
  if (/^#[0-9a-f]{3,8}$/i.test(text)) return false; // palette
  if (/^[a-z0-9-]+$/.test(text)) return false;      // ids and slugs
  return /[.!?…]$/.test(text) || text.length > 40;
}

export async function buildScript() {
  const CURATED = await curatedLines();
  const lines = [];
  const seen = new Map(); // normalised text -> line, so one sentence bakes once

  const maxPrice = () => Math.max(1, ...SHOP_ITEMS.map((item) => item.price ?? 0));

  // `force` is for the phonics pack: a phoneme is spoken as "sss" and a word
  // as "sun", both shorter than a sentence, and both must still be baked.
  const add = (family, text, voice = VOICE_OF.pip, { force = false } = {}) => {
    if (!force && !speakable(text)) return;
    const key = normalise(text).toLowerCase();
    if (seen.has(key)) return;
    const line = { id: `${family}-${hashOf(text)}`, text: String(text).trim(), voice, family };
    seen.set(key, line);
    lines.push(line);
  };

  // Curated lines keep their hand-written ids: they are referenced by tests and
  // by the release notes, and a child should never hear them change voice.
  for (const line of CURATED) seen.set(normalise(line.text).toLowerCase(), line);

  // ---- stations: the question, the hint, and the sign -----------------------
  for (const zone of content.ZONES) {
    for (const station of zone.stations ?? []) {
      add('station-prompt', station.prompt, VOICE_OF.pip);
      add('station-hint', station.hint, VOICE_OF.pip);
      add('station-sign', station.sign?.text, VOICE_OF.pip);
    }
    for (const creature of zone.creatures ?? []) {
      add('creature-fact', creature.fact, VOICE_OF.creature);
      if (creature.species) add('creature-intro', `This is a ${creature.species}. ${creature.fact}`, VOICE_OF.creature);
    }
  }

  // ---- Pip's own lines ------------------------------------------------------
  for (const text of Object.values(content.PIP_LINES ?? {})) add('pip-line', text, VOICE_OF.pip);
  for (const text of content.PRAISE_LINES ?? []) add('praise', text, VOICE_OF.pip);
  for (const text of content.ENCOURAGE_LINES ?? []) add('encourage', text, VOICE_OF.pip);
  for (const text of content.CREATURE_GREETINGS ?? []) add('greeting', text, VOICE_OF.creature);

  // ---- world puzzles --------------------------------------------------------
  for (const puzzle of WORLD_PUZZLES) {
    add('puzzle-instruction', puzzle.instruction, VOICE_OF.pip);
    add('puzzle-hint', puzzle.hint, VOICE_OF.pip);
    add('puzzle-success', puzzle.success, VOICE_OF.pip);
    add('puzzle-success', successLine(puzzle), VOICE_OF.pip);
    // B-15: the Sun Clock can be played again after its gate is open. Both the
    // invitation and the practice completion are whole authored sentences.
    add('puzzle-replay', puzzle.replay, VOICE_OF.pip);
    add('puzzle-success', puzzle.replaySuccess, VOICE_OF.pip);
    add('sunstone-discovery', puzzle.discovery, VOICE_OF.pip);
    add('puzzle-wrong', puzzle.wrong, VOICE_OF.pip);
    add('puzzle-wrong', wrongLine(puzzle), VOICE_OF.pip);
    add('puzzle-wrong', wrongLine(puzzle, { last: true }), VOICE_OF.pip);
    add('puzzle-wrong', wrongLine(puzzle, { miss: 3, reshuffle: true }), VOICE_OF.pip);
    // The counting cairn asks one whole sentence per round ("Fifteen. Which
    // stone comes next?"). Baking the sentence, not stitching a number word to
    // a question, keeps the prompt in one breath and one clip.
    for (const choice of puzzle.choices ?? []) {
      // B-18: a choice stone speaks only its own sound or word when tapped, so
      // each one is forced into the pack even though it is shorter than a line.
      if (choice.say) add('puzzle-choice', choice.say, VOICE_OF.pip, { force: true });
    }
    for (const round of puzzle.rounds ?? []) {
      add('puzzle-round', round.line, VOICE_OF.pip);
      // B-14 rounds carry the short turn reminder and the direction hint as
      // whole authored sentences. Bake each one; never stitch a direction to a
      // letter at play time.
      add('puzzle-round', round.turn, VOICE_OF.pip);
      add('puzzle-hint', round.hint, VOICE_OF.pip);
      add('puzzle-success', round.success, VOICE_OF.pip);
    }
  }
  // B-17: each loose plank names its own length when tapped. These are whole
  // clauses, not stitched number words, so a slow tap cannot scramble them.
  for (const steps of MEASURE_PLANKS) add('measure-plank', plankLine(steps), VOICE_OF.pip);

  // ---- secrets, gates and the hollow ---------------------------------------
  for (const secret of SECRETS) {
    add('secret-hidden', secret.hidden, VOICE_OF.pip);
    add('secret-clue', secret.clue, VOICE_OF.narrator);
    add('gate-teach', secret.gate?.teach, VOICE_OF.narrator);
    add('gate-open', secret.gate?.open, VOICE_OF.narrator);
  }
  for (const gate of HOLLOW_GATES ?? []) {
    add('hollow-gate', gate.teach, VOICE_OF.narrator);
    add('hollow-gate', gate.open, VOICE_OF.narrator);
  }
  add('hollow-wake', HOLLOW.wake, VOICE_OF.narrator);
  add('hollow-asleep', HOLLOW.asleep, VOICE_OF.pip);
  add('hollow-goal', HOLLOW.goal, VOICE_OF.pip);
  for (const loot of HOLLOW_LOOT) add('loot-line', loot.line, VOICE_OF.narrator);

  // ---- the market -----------------------------------------------------------
  for (const item of SHOP_ITEMS) {
    add('market-line', item.line, VOICE_OF.momo);
    add('market-blurb', `${item.name}. ${item.blurb}.`, VOICE_OF.momo);
    add('market-price', priceLine(item), VOICE_OF.momo);
    add('market-pay', payLine(item), VOICE_OF.momo);
    add('market-owned', `${item.name} is already yours!`, VOICE_OF.momo);
  }
  add('market-greet', 'Welcome to my market! Your sparkles can buy my lovely gifts.', VOICE_OF.momo);
  add('market-leave', 'Come back any time!', VOICE_OF.momo);
  add('market-owned', 'You already have that one! It is yours for ever.', VOICE_OF.momo);
  // B-16: the counting tray's short lines. Each coin value and each possible
  // change amount is its own clip, so the value a child drops and the change
  // Momo returns are never stitched from fragments or left to device TTS.
  for (const value of COIN_VALUES) add('coin-value', coinValueLine(value), VOICE_OF.momo);
  for (const change of [0, 10, 20, 30, 40]) add('coin-change', changeLine(change), VOICE_OF.momo);
  // A shortfall is a real number between 1 and the priciest gift, so every one
  // of them is a real clip: a child hears "you need seven more", never a
  // placeholder, and never the device voice. The range comes from the shop
  // itself, so raising a price regenerates exactly the clips that changed.
  for (let n = 1; n <= maxPrice(); n += 1) {
    add('market-poor', `You need ${n} more sparkles for that. Sparkles hide all over the islands!`, VOICE_OF.momo);
  }

  // ---- the star tree workshop ----------------------------------------------
  for (const item of ORNAMENTS) {
    add('shard-line', item.line, VOICE_OF.pip);
    add('shard-place', item.placeLine, VOICE_OF.pip);
    const where = item.market ? "Momo's market" : item.island;
    if (where) add('hang-need', `You need the ${item.name} shard for that outline. It is hiding on ${where}.`, VOICE_OF.pip);
  }
  add('hang-placed', 'That shape is already hanging! Try one of the other outlines.', VOICE_OF.pip);
  add('workshop-done', 'Oh! Look at the Star Tree! Every single shape is glowing!', VOICE_OF.momo);
  add('workshop-done', 'You decorated the whole tree yourself. I will remember this forever!', VOICE_OF.pip);

  // ---- gathering and gifts --------------------------------------------------
  for (const text of Object.values(CURIO_LINES ?? {})) add('curio-line', text, VOICE_OF.pip);
  for (const stone of ['stone', 'crystal', 'leaf', 'petal', 'dust', 'mote']) {
    add('stone-fact', stoneFact(stone), VOICE_OF.narrator);
  }
  for (const [kind, stages] of Object.entries(GIFT_LINES ?? {})) {
    for (const text of stages ?? []) add('gift-line', text, VOICE_OF.momo);
    add('gift-full', GIFT_FULL?.[kind], VOICE_OF.momo);
    add('gift-empty', GIFT_EMPTY?.[kind], VOICE_OF.momo);
    add('basket-hint', BASKET_HINT?.[kind], VOICE_OF.momo);
  }
  for (let wishes = 0; wishes <= ARBOR_MAX; wishes += 1) add('moon-line', moonPhase(wishes).line, VOICE_OF.momo);
  for (let stage = 1; stage <= ARBOR_MAX; stage += 1) {
    const text = ARBOR_LINES[Math.min(ARBOR_LINES.length - 1, stage - 1)];
    add('arbor-line', text, VOICE_OF.momo);
  }
  add('arbor-empty', ARBOR_EMPTY, VOICE_OF.momo);
  add('arbor-hint', 'The arbor loves any bundle. Gather one and bring it back!', VOICE_OF.momo);

  // ---- travel guidance (templates over zone and puzzle names) ---------------
  for (const zone of content.ZONES) {
    if (zone.kind === 'hub') continue;
    add('travel-arch', `Follow Pip to the arch for ${zone.name}. Walk through it to find a Starberry.`, VOICE_OF.pip);
  }
  for (const puzzle of WORLD_PUZZLES) {
    add('travel-puzzle', `Follow Pip to ${puzzle.title}. ${puzzle.travel ?? puzzle.instruction}`, VOICE_OF.pip);
  }

  // ---- phonics: the 44 sounds, and the words they build ----------------------
  // B-02. Every sound is baked once in Pip's voice, from the spelling that is
  // *said* rather than the letter's name ("sss", never "ess"). The arch zaps
  // these by id, so the pack has to be complete even though the first gate only
  // asks for three of them.
  for (const sound of PHONEMES) add('phoneme', sound.say, VOICE_OF.pip, { force: true });
  for (const word of BLEND_WORDS) add('blend-word', word.word, VOICE_OF.pip, { force: true });

  // B-18. Sight words are whole printed words, not sounded out. Bake every one
  // the story tree can put on a stone so "the" is a word, never "tuh-huh-eh".
  for (const word of SIGHT_WORDS) add('sight-word', word, VOICE_OF.pip, { force: true });

  // B-12. Number words are baked for every count the crossing can ask for, so
  // "seven" is the same seven in every build and needs no installed voice.
  for (const word of NUMBER_WORDS) add('number-word', word, VOICE_OF.pip, { force: true });

  // ---- sentences held in gameplay variables ---------------------------------
  // `scripts/voice-extras.mjs` collects the copy that is picked into a variable
  // and spoken later, which a `say('…')` scan cannot see.
  for (const line of CALL_SITE_LINES) add('call-site', line.text, VOICE_OF[line.voice] ?? VOICE_OF.pip);

  // ---- literals written straight into the call sites ------------------------
  for (const literal of scanLiterals()) add('line', literal, VOICE_OF.pip);

  return {
    // Generated lines only: the curated ones live in src/dialogue.js and are
    // concatenated with these at runtime, so nothing is baked twice.
    lines,
    curated: CURATED.length,
    count: CURATED.length + lines.length,
    families: familiesOf(lines),
    gaps: KNOWN_GAPS,
  };
}

function familiesOf(lines) {
  const out = new Map();
  for (const line of lines) {
    if (!line.family) continue;
    out.set(line.family, (out.get(line.family) ?? 0) + 1);
  }
  return Object.fromEntries([...out.entries()].sort((a, b) => b[1] - a[1]));
}

/**
 * Sentences passed literally to the voice, e.g. `voice.say('Come back any
 * time!')`, plus the `{ text: '...', face }` lines of a say chain. Templates
 * with substitutions are enumerated above from their data instead.
 */
export function scanLiterals() {
  const found = [];
  const files = [];
  for (const entry of readdirSync(new URL('src/', ROOT), { withFileTypes: true })) {
    if (entry.isFile() && entry.name.endsWith('.js')) files.push(`src/${entry.name}`);
    if (entry.isDirectory()) {
      for (const inner of readdirSync(new URL(`src/${entry.name}/`, ROOT))) {
        if (inner.endsWith('.js')) files.push(`src/${entry.name}/${inner}`);
      }
    }
  }
  const skip = new Set(['src/dialogue.js', 'src/voice-clips.js', 'src/spoken-lines.js']);
  for (const file of files) {
    if (skip.has(file)) continue;
    const source = readFileSync(new URL(file, ROOT), 'utf8');
    for (const match of source.matchAll(/[?.]?\bsay\(\s*(['"`])((?:\\.|(?!\1)[^\\])*)\1/g)) {
      const quote = match[1];
      const body = match[2];
      if (body.includes('${')) continue; // template: enumerated from its data
      found.push(unescape(body, quote));
    }
    for (const match of source.matchAll(/\{\s*text:\s*(['"])((?:\\.|(?!\1)[^\\])*)\1/g)) {
      if (match[2].includes('${')) continue;
      found.push(unescape(match[2], match[1]));
    }
  }
  return found;
}

function unescape(body, quote) {
  return body.replace(new RegExp(`\\\\${quote}`, 'g'), quote).replace(/\\n/g, ' ').replace(/\\\\/g, '\\');
}

/** The generated module: plain data, so the runtime carries no three.js. */
export function renderModule(script) {
  const lines = script.lines.map(({ id, text, voice, family }) => ({
    id,
    text,
    voice,
    ...(family ? { family } : {}),
  }));
  const families = Object.entries(script.families)
    .map(([name, n]) => `//   ${name}: ${n}`)
    .join('\n');
  return `// Generated by scripts/voice-script.mjs from the real content modules.
// Do not edit by hand: change the content (or the template), then run
//   node scripts/voice-script.mjs --write
// The coverage test fails if this file is out of date.
//
// ${lines.length} lines, by family:
${families}
export const SPOKEN = ${JSON.stringify(lines, null, 2)};
`;
}

// `import.meta.url.endsWith(argv[1].split('/').pop())` looks fine on a Unix
// runner and is a silent no-op on Windows, where argv[1] is a backslash path.
// That made `--write` exit 0 without writing anything, and the Windows build
// failed on a missing generated module.
const invokedDirectly = process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url);

if (invokedDirectly) {
  const script = await buildScript();
  if (process.argv.includes('--write')) {
    writeFileSync(new URL('src/spoken-lines.js', ROOT), renderModule(script));
    console.log(`voice-script: wrote ${script.count} lines to src/spoken-lines.js`);
  } else {
    console.log(`voice-script: ${script.count} lines`);
    for (const [family, n] of Object.entries(script.families)) console.log(`  ${family.padEnd(20)} ${n}`);
  }
  for (const gap of script.gaps) console.log(`  GAP ${gap.family}: ${gap.why}`);
}
