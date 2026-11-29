/**
 * Phonics: the sounds, the words they make, and the rules of a blending gate.
 *
 * B-02 in the backlog asks for a phoneme pack and a CVC word bank, and B-11
 * turns those into a place a child can play: a Sound Arch with three empty
 * sockets that fills with light as the word is sounded out, one stone at a time.
 *
 * Rules only — no scene, no DOM, no save, no sound. The arch lives in
 * `src/world/puzzleArt.js` (it reuses the pattern lift's sockets), the wiring in
 * `src/game/game.js`, and the clips are baked like every other spoken line by
 * `scripts/voice-script.mjs`.
 *
 * The `say` field is the sound *said*, not the letter *named*: a child learning
 * to blend needs /sss/ and /mmm/, never "ess" and "em". Kokoro reads these
 * spellings as approximations of the phoneme rather than as a phonetic
 * alphabet, so they carry the same human-listening caveat as the rest of the
 * library.
 */

/** The 44 sounds, in the order they are usually taught. */
export const PHONEMES = [
  { id: 's', letter: 'S', say: 'sss' },
  { id: 'a', letter: 'A', say: 'ah' },
  { id: 't', letter: 'T', say: 'tuh' },
  { id: 'p', letter: 'P', say: 'puh' },
  { id: 'i', letter: 'I', say: 'ih' },
  { id: 'n', letter: 'N', say: 'nnn' },
  { id: 'm', letter: 'M', say: 'mmm' },
  { id: 'd', letter: 'D', say: 'duh' },
  { id: 'g', letter: 'G', say: 'guh' },
  { id: 'o', letter: 'O', say: 'aw' },
  { id: 'c', letter: 'C', say: 'kuh' },
  { id: 'k', letter: 'K', say: 'kuh' },
  { id: 'e', letter: 'E', say: 'eh' },
  { id: 'u', letter: 'U', say: 'uh' },
  { id: 'r', letter: 'R', say: 'rrr' },
  { id: 'h', letter: 'H', say: 'huh' },
  { id: 'b', letter: 'B', say: 'buh' },
  { id: 'f', letter: 'F', say: 'fff' },
  { id: 'l', letter: 'L', say: 'lll' },
  { id: 'j', letter: 'J', say: 'juh' },
  { id: 'v', letter: 'V', say: 'vvv' },
  { id: 'w', letter: 'W', say: 'wuh' },
  { id: 'x', letter: 'X', say: 'ks' },
  { id: 'y', letter: 'Y', say: 'yuh' },
  { id: 'z', letter: 'Z', say: 'zzz' },
  { id: 'qu', letter: 'QU', say: 'kwuh' },
  { id: 'ch', letter: 'CH', say: 'chuh' },
  { id: 'sh', letter: 'SH', say: 'shh' },
  { id: 'th', letter: 'TH', say: 'thh' },
  { id: 'ng', letter: 'NG', say: 'ngg' },
  { id: 'ai', letter: 'AI', say: 'ay' },
  { id: 'ee', letter: 'EE', say: 'eee' },
  { id: 'igh', letter: 'IGH', say: 'eye' },
  { id: 'oa', letter: 'OA', say: 'oh' },
  { id: 'oo', letter: 'OO', say: 'ooo' },
  { id: 'uu', letter: 'UU', say: 'uu' },
  { id: 'ar', letter: 'AR', say: 'arr' },
  { id: 'or', letter: 'OR', say: 'orr' },
  { id: 'ur', letter: 'UR', say: 'urr' },
  { id: 'ow', letter: 'OW', say: 'oww' },
  { id: 'oi', letter: 'OI', say: 'oy' },
  { id: 'ear', letter: 'EAR', say: 'ear' },
  { id: 'air', letter: 'AIR', say: 'air' },
  { id: 'er', letter: 'ER', say: 'err' },
];

const BY_ID = new Map(PHONEMES.map((sound) => [sound.id, sound]));

export function phonemeById(id) {
  return BY_ID.get(id) ?? null;
}

/** What is spoken for a sound. Unknown ids are never spoken. */
export function phonemeSay(id) {
  return BY_ID.get(id)?.say ?? null;
}

/** The stone face for a sound: its letters, readable at a distance. */
export function phonemeGlyph(id) {
  return { kind: 'word', text: BY_ID.get(id)?.letter ?? '?' };
}

/**
 * The first words a child blends. Every one is a real three-sound word whose
 * letters say their own sound, so sounding it out actually produces the word.
 */
export const CVC_WORDS = [
  { id: 'sun', word: 'sun', sounds: ['s', 'u', 'n'] },
  { id: 'cat', word: 'cat', sounds: ['c', 'a', 't'] },
  { id: 'map', word: 'map', sounds: ['m', 'a', 'p'] },
  { id: 'dog', word: 'dog', sounds: ['d', 'o', 'g'] },
  { id: 'pig', word: 'pig', sounds: ['p', 'i', 'g'] },
  { id: 'hen', word: 'hen', sounds: ['h', 'e', 'n'] },
  { id: 'bug', word: 'bug', sounds: ['b', 'u', 'g'] },
  { id: 'net', word: 'net', sounds: ['n', 'e', 't'] },
  { id: 'ram', word: 'ram', sounds: ['r', 'a', 'm'] },
  { id: 'fox', word: 'fox', sounds: ['f', 'o', 'x'] },
];

/**
 * The next step after pure CVC: a digraph is two letters but still one sound.
 * `fish` is fff + ih + shh, so sounding it out really does produce the word,
 * while the child meets `sh` as a single thing to listen for.
 */
export const DIGRAPH_WORDS = [
  { id: 'fish', word: 'fish', sounds: ['f', 'i', 'sh'] },
];

/** Every word a blending station may ask for. */
export const BLEND_WORDS = [...CVC_WORDS, ...DIGRAPH_WORDS];

const WORD_BY_ID = new Map(BLEND_WORDS.map((word) => [word.id, word]));

export function wordById(id) {
  return WORD_BY_ID.get(id) ?? null;
}

export function soundsOf(id) {
  return wordById(id)?.sounds ?? [];
}

/** The word in capitals, as it is painted across the arch when it is finished. */
export function spellWord(id) {
  return (wordById(id)?.word ?? '').toUpperCase();
}

/**
 * The sound the arch is waiting for. Progress only ever moves forward: a wrong
 * stone never takes back a sound the child has already built.
 */
export function blendStep(wordId, progress = 0) {
  return soundsOf(wordId)[Math.max(0, progress)] ?? null;
}

export function blendIsNext(wordId, progress, soundId) {
  return blendStep(wordId, progress) === soundId;
}

export function blendComplete(wordId, progress = 0) {
  const sounds = soundsOf(wordId);
  return sounds.length > 0 && progress >= sounds.length;
}

/**
 * A distractor sound for a word: one that is not in it, so a choice can never be
 * right by accident. Preference goes to a sound the child has already met.
 */
export function distractorFor(wordId, pool = ['p', 'm', 't', 's', 'n', 'l']) {
  const used = new Set(soundsOf(wordId));
  return pool.find((id) => BY_ID.has(id) && !used.has(id)) ?? 'l';
}
