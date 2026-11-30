// The authored voice script.
//
// Every line here is baked once, offline, into an Ogg Opus clip by
// `scripts/bake-voice.mjs` using Kokoro-82M (Apache-2.0). Nothing is synthesised
// at play time, nothing is fetched, and no voice needs to be installed on the
// device. `Voice.say` looks a line up by its normalised text, so any existing
// `voice.say('...')` call that matches a registered line plays the clip and
// everything else still falls back to the old engine.
//
// Voices: Pip is `af_heart` (warm, unhurried). The narrator is `am_michael`
// (lower, calmer). Add a line here, run the bake, and the coverage test fails
// until the clip exists.

import { SPOKEN } from './spoken-lines.js';

// One voice per character. Pip is the guide a child spends the most time with,
// Momo runs the market and the garden, and the creatures are visitors.
export const VOICES = {
  pip: 'af_heart',
  narrator: 'am_michael',
  momo: 'af_bella',
  creature: 'am_puck',
};

export const CURATED = [
  // ---- meeting Pip -------------------------------------------------------
  { id: 'pip-hello', text: 'Hello! I am Pip. I am so glad you came.', voice: 'pip' },
  { id: 'pip-look', text: 'Look around with your mouse, or with the stick on a controller.', voice: 'pip' },
  { id: 'pip-walk', text: 'Walk with the arrow keys, or push the left stick.', voice: 'pip' },
  { id: 'pip-zap', text: 'Press the big button to use your whisk. Try it on something glowing!', voice: 'pip' },
  { id: 'pip-gather', text: 'You can gather petals, dust and motes. They grow back, so take your time.', voice: 'pip' },
  { id: 'pip-repeat', text: 'If you forget what to do, press R and I will tell you again.', voice: 'pip' },

  // ---- the guided title (B-07) ------------------------------------------
  { id: 'title-walk', text: 'Look! This is how I walk.', voice: 'pip' },
  { id: 'title-look', text: 'And this is how I look around.', voice: 'pip' },
  { id: 'title-zap', text: 'This is my whisk. Zap! It tickles.', voice: 'pip' },
  { id: 'title-play', text: 'When you are ready, press the big glowing button. I will wait right here.', voice: 'pip' },

  // ---- the meadow --------------------------------------------------------
  { id: 'meadow-goal', text: 'Five paths leave the meadow. Each one hides a Starberry. Let us go!', voice: 'pip' },
  { id: 'meadow-arch', text: 'Choose a glowing arch. Each one leads somewhere new.', voice: 'pip' },
  { id: 'meadow-tree', text: 'That is the Star Tree. It wakes up when you bring Starberries home.', voice: 'pip' },

  // ---- praise and second chances ----------------------------------------
  { id: 'praise-starberry', text: 'You found a Starberry! Beautiful work!', voice: 'pip' },
  { id: 'praise-perfect', text: 'Amazing work! You did that all by yourself.', voice: 'pip' },
  { id: 'retry-gentle', text: 'Not quite. Have another go. There is no hurry at all.', voice: 'pip' },
  { id: 'retry-hint', text: 'Here is a little hint. Look for the one that glows a bit brighter.', voice: 'pip' },
  { id: 'cheer-small', text: 'Yes! Beautiful!', voice: 'pip' },
  { id: 'cheer-big', text: 'You did it! The whole hollow is sparkling now!', voice: 'pip' },

  // ---- the Star Tree ----------------------------------------------------
  { id: 'tree-all', text: 'You found all five Starberries! Bring them to the Star Tree in the meadow!', voice: 'pip' },
  { id: 'tree-wake', text: 'The Star Tree is waking up! Look at all those lights!', voice: 'narrator' },
  { id: 'tree-keep', text: 'You can keep exploring forever. There are still sparkles hiding everywhere!', voice: 'pip' },
  { id: 'grotto-open', text: 'You woke the grotto! There is something in the chest.', voice: 'pip' },

  // ---- grown-up moments --------------------------------------------------
  { id: 'pause-invite', text: 'Take a break whenever you like. The hollow will wait for you.', voice: 'pip' },
  { id: 'goodbye', text: 'Come back any time! I will keep the lanterns warm.', voice: 'pip' },
  { id: 'hollow-welcome', text: 'This is Lantern Hollow. Everything here is made of quiet light.', voice: 'narrator' },

  // ---- pattern peaks (a memory game with a voice) ------------------------
  { id: 'pattern-watch', text: 'Watch the order, then copy it. One, two, three. Ready?', voice: 'pip' },
  { id: 'pattern-again', text: 'Now you! Same order!', voice: 'pip' },
];

// The hand-authored lines above, plus everything compiled from the content
// modules by `scripts/voice-script.mjs`. Curated ids come first so they keep
// their stable names; everything else is generated and hash-id'd.
export const LINES = [...CURATED, ...SPOKEN];

const normalise = (text) => String(text)
  .replace(/[\u2018\u2019]/g, "'")
  .replace(/[\u201C\u201D]/g, '"')
  .replace(/\s+/g, ' ')
  .trim()
  .toLowerCase();

const BY_TEXT = new Map(LINES.map((line) => [normalise(line.text), line]));
const BY_ID = new Map(LINES.map((line) => [line.id, line]));

/** The script entry for a spoken string, if one exists. */
export function lineForText(text) {
  return BY_TEXT.get(normalise(text)) ?? null;
}

export function lineForId(id) {
  return BY_ID.get(id) ?? null;
}

export function allLineIds() {
  return LINES.map((line) => line.id);
}

export { normalise as normaliseLine };
