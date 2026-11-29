// One-off edit script for iteration 38 (the Sound Arch).
//
// The blending work touches `src/game/game.js` (100 kB) and
// `src/world/puzzleArt.js` (46 kB). Both are far too large to send through the
// contents API, which truncates large writes, so the edits arrive as exact
// replacements and are applied on the runner by apply-38.yml *before* the tests
// run. If an anchor is missing the script throws and nothing is committed.
import { readFileSync, writeFileSync } from 'node:fs';

const EDITS = {
  'src/game/game.js': [
    [
      "import { buildPuzzleSite } from '../world/puzzleArt.js';",
      "import { buildPuzzleSite } from '../world/puzzleArt.js';\nimport { phonemeSay } from './phonics.js';",
    ],
    [
      "    if (def.kind === 'pattern' && def.sequence) {\n" +
      "      // Three rising notes mirror the three shapes a child must enter.\n" +
      "      def.sequence.forEach((_, i) => {\n" +
      "        this.timers.push({ t: 2.1 + i * 0.55, fn: () => this.audio.chime(i) });\n" +
      "      });\n" +
      "    }\n" +
      "  }",
      "    if (def.kind === 'pattern' && def.sequence) {\n" +
      "      // Three rising notes mirror the three shapes a child must enter.\n" +
      "      def.sequence.forEach((_, i) => {\n" +
      "        this.timers.push({ t: 2.1 + i * 0.55, fn: () => this.audio.chime(i) });\n" +
      "      });\n" +
      "    }\n" +
      "    if (def.kind === 'blend' && def.sequence) this._demoSounds(def);\n" +
      "  }\n" +
      "\n" +
      "  /**\n" +
      "   * The demonstration for a blending arch: the three sounds, one after\n" +
      "   * another, after Pip has finished the spoken instruction. Waiting on\n" +
      "   * `voice.busy` instead of a guessed duration means the demonstration never\n" +
      "   * cuts off the sentence that explains it.\n" +
      "   */\n" +
      "  _demoSounds(def) {\n" +
      "    const sounds = (def.sequence ?? []).map((id) => phonemeSay(id)).filter(Boolean);\n" +
      "    if (!sounds.length) return;\n" +
      "    let tries = 0;\n" +
      "    const play = () => {\n" +
      "      if (this.voice.busy && (tries += 1) < 8) {\n" +
      "        this.timers.push({ t: 1.3, fn: play });\n" +
      "        return;\n" +
      "      }\n" +
      "      sounds.forEach((text, i) => {\n" +
      "        this.timers.push({ t: 0.2 + i * 0.9, fn: () => this.voice.say(text, { interrupt: true }) });\n" +
      "      });\n" +
      "    };\n" +
      "    this.timers.push({ t: 1.2, fn: play });\n" +
      "  }",
    ],
    [
      "      site.applyStep(next);\n" +
      "      this.audio.chime(Math.min(4, next));",
      "      site.applyStep(next);\n" +
      "      // A blending step is a *sound*, not a note: the arch says the phoneme\n" +
      "      // the stone carries, so building the word is audible as well as visible.\n" +
      "      const phoneme = def.kind === 'blend' ? phonemeSay(stone.id) : null;\n" +
      "      if (phoneme) this.voice.say(phoneme, { interrupt: true });\n" +
      "      else this.audio.chime(Math.min(4, next));",
    ],
    [
      "    this.audio.wrong();\n" +
      "    this.companion?.droop();\n" +
      "    stone.setState('wrong');",
      "    // Before the hint, the stone says the sound it carries. That is how a\n" +
      "    // child explores a blending arch without reading: tap a stone, hear it.\n" +
      "    const tappedSound = def.kind === 'blend' ? phonemeSay(stone.id) : null;\n" +
      "    if (tappedSound) this.voice.say(tappedSound, { interrupt: true });\n" +
      "    this.audio.wrong();\n" +
      "    this.companion?.droop();\n" +
      "    stone.setState('wrong');",
    ],
  ],

  'src/world/puzzleArt.js': [
    [
      "  else if (def.kind === 'pattern') mechanism = buildPatternLift(island, def, accent);",
      "  else if (def.kind === 'pattern') mechanism = buildPatternLift(island, def, accent);\n" +
      "  // The blending arch is the pattern lift's skeleton: an arch of empty\n" +
      "  // sockets that fills as each sound is earned. Same mechanics, new question.\n" +
      "  else if (def.kind === 'blend') mechanism = buildPatternLift(island, def, accent);",
    ],
  ],

  'src/game/worldPuzzles.js': [
    [
      "import { narrowAfter } from './progress.js';",
      "import { narrowAfter } from './progress.js';\nimport { phonemeGlyph, distractorFor } from './phonics.js';",
    ],
    [
      "    answer: 'moss',\n" +
      "    // The gate hides a real dell: a hedge ring with the arch as its only way in.\n" +
      "    pocket: { x: 42.4, z: 18.8, r: 7 },\n" +
      "  },",
      "    answer: 'moss',\n" +
      "    // The gate hides a real dell: a hedge ring with the arch as its only way in.\n" +
      "    pocket: { x: 42.4, z: 18.8, r: 7 },\n" +
      "  },\n" +
      "\n" +
      "  // The Sound Arch: the blending gate (B-11). Three empty sockets wait on the\n" +
      "  // arch; each sound stone carries one letter. Zap them in the order you hear\n" +
      "  // them and the word paints itself into the arch, which lifts a little sky\n" +
      "  // shelf into reach. Nothing is read: the child hears /sss/ /uh/ /nnn/, taps\n" +
      "  // the stones that make those sounds, and the place changes. `sequence` is\n" +
      "  // deliberate reuse — the shared pattern machinery already gives\n" +
      "  // step-by-step progress, forgiving retries and narrowing.\n" +
      "  {\n" +
      "    id: 'grove-sounds',\n" +
      "    zone: 'grove',\n" +
      "    kind: 'blend',\n" +
      "    subject: 'letters',\n" +
      "    title: 'The Sound Arch',\n" +
      "    at: { x: -8, z: -40 },\n" +
      "    faceTo: { x: 0, z: 0 },\n" +
      "    icon: '🎨',\n" +
      "    word: 'sun',\n" +
      "    instruction:\n" +
      "      'This arch has three empty sockets. Listen: sss... uhh... nnn. Three sounds! Zap the stones in that order and the arch will paint the word for you.',\n" +
      "    hint: 'Sss... uhh... nnn. That is sun! Zap the stone that says sss first, then uhh, then nnn.',\n" +
      "    success: 'Sss... uhh... nnn... sun! You blended the sounds yourself, and the arch is full of light!',\n" +
      "    wrong: 'That sound is not next. Listen again: sss... uhh... nnn. Try the first sound.',\n" +
      "    pattern: [],\n" +
      "    sequence: ['s', 'u', 'n'],\n" +
      "    choices: [\n" +
      "      { id: 's', glyph: phonemeGlyph('s'), at: { x: -13.4, z: -33.6 } },\n" +
      "      { id: 'u', glyph: phonemeGlyph('u'), at: { x: -9.4, z: -32.4 } },\n" +
      "      { id: 'n', glyph: phonemeGlyph('n'), at: { x: -5.4, z: -33.8 } },\n" +
      "      { id: 'p', glyph: phonemeGlyph(distractorFor('sun')), at: { x: -2.4, z: -35.6 } },\n" +
      "    ],\n" +
      "    answer: 's',\n" +
      "    // The reward is reachable only by the arch: it lifts a shelf once the\n" +
      "    // word is built, and the shelf is where the sparkle cache sits.\n" +
      "    shelf: { x: -9.6, z: -48, r: 5 },\n" +
      "  },",
    ],
    [
      "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add'];",
      "export const PUZZLE_KINDS = ['word', 'count', 'sound', 'pattern', 'add', 'blend'];",
    ],
    [
      "    case 'pattern': return 'completing a pattern';\n" +
      "    case 'add': return 'adding two groups';",
      "    case 'pattern': return 'completing a pattern';\n" +
      "    case 'add': return 'adding two groups';\n" +
      "    case 'blend': return 'blending sounds into a word';",
    ],
  ],

  'scripts/voice-script.mjs': [
    [
      "import { CALL_SITE_LINES } from '../src/voice-lines.js';",
      "import { CALL_SITE_LINES } from '../src/voice-lines.js';\nimport { PHONEMES, CVC_WORDS } from '../src/game/phonics.js';",
    ],
    [
      "  const add = (family, text, voice = VOICE_OF.pip) => {\n" +
      "    if (!speakable(text)) return;",
      "  // `force` is for the phonics pack: a phoneme is spoken as \"sss\" and a word\n" +
      "  // as \"sun\", both shorter than a sentence, and both must still be baked.\n" +
      "  const add = (family, text, voice = VOICE_OF.pip, { force = false } = {}) => {\n" +
      "    if (!force && !speakable(text)) return;",
    ],
    [
      "  // ---- sentences held in gameplay variables ---------------------------------",
      "  // ---- phonics: the 44 sounds, and the words they build ----------------------\n" +
      "  // B-02. Every sound is baked once in Pip's voice, from the spelling that is\n" +
      "  // *said* rather than the letter's name (\"sss\", never \"ess\"). The arch zaps\n" +
      "  // these by id, so the pack has to be complete even though the first gate only\n" +
      "  // asks for three of them.\n" +
      "  for (const sound of PHONEMES) add('phoneme', sound.say, VOICE_OF.pip, { force: true });\n" +
      "  for (const word of CVC_WORDS) add('blend-word', word.word, VOICE_OF.pip, { force: true });\n" +
      "\n" +
      "  // ---- sentences held in gameplay variables ---------------------------------",
    ],
  ],

  'tests/worldPuzzles.test.js': [
    [
      "test('six puzzles, one in every world, and several kinds of knowing', () => {\n" +
      "  assert.equal(WORLD_PUZZLES.length, 6);\n" +
      "  assert.equal(new Set(PUZZLE_IDS).size, 6);",
      "test('seven world challenges, at least one in every world, and several kinds', () => {\n" +
      "  assert.equal(WORLD_PUZZLES.length, 7);\n" +
      "  assert.equal(new Set(PUZZLE_IDS).size, 7);",
    ],
    [
      "  for (const zone of ZONES.filter((z) => z.kind !== 'hub')) {\n" +
      "    assert.equal(puzzlesInZone(zone.id).length, 1, `${zone.id} has exactly one world challenge`);\n" +
      "  }",
      "  for (const zone of ZONES.filter((z) => z.kind !== 'hub')) {\n" +
      "    assert.ok(puzzlesInZone(zone.id).length >= 1, `${zone.id} has a world challenge`);\n" +
      "  }\n" +
      "  // The grove is the reading world, so it holds both the word gate and the\n" +
      "  // Sound Arch that teaches a child to build a word out of its sounds.\n" +
      "  assert.equal(puzzlesInZone('grove').length, 2, 'the grove teaches reading and blending');",
    ],
    [
      "    assert.match(puzzleSkill(puzzle), /reading|counting|matching|pattern|adding/);",
      "    assert.match(puzzleSkill(puzzle), /reading|counting|matching|pattern|adding|blending/);",
    ],
  ],

  'CHANGELOG.md': [
    [
      "## Unreleased\n\n_Nothing yet. The next iteration (B-11 blending) adds its entry here._\n",
      "## Unreleased\n\n" +
      "**The Sound Arch: hear a word, then build it.**\n\n" +
      "- A new arch in Letterleaf Grove is waiting for its word. Three stones each carry\n" +
      "  a sound — sss, uhh, nnn. Tap them in the order you hear them, and the arch\n" +
      "  paints the word into its empty sockets as it fills with light.\n" +
      "- Every sound in the game can now be spoken: 44 sounds, from sss and mmm to shh\n" +
      "  and ay, plus ten little words to build with them.\n" +
      "- Tap a stone and it says its own sound, so you can try sounds until the word\n" +
      "  comes together. A sound that is not next never takes away the ones you built.\n" +
      "- Finishing the word lifts a little sky shelf that was out of reach: the place\n" +
      "  changes, not just the score.\n",
    ],
  ],
};

let files = 0;
for (const [path, pairs] of Object.entries(EDITS)) {
  let src = readFileSync(path, 'utf8');
  for (const [from, to] of pairs) {
    if (!src.includes(from)) throw new Error(`${path}: anchor not found: ${from.split('\\n')[0].slice(0, 70)}`);
    src = src.replace(from, to);
  }
  writeFileSync(path, src);
  files += 1;
  console.log(`edited ${path}`);
}
console.log(`apply-38: ${files} files edited`);
