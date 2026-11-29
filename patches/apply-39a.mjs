// One-off edit script for iteration 39 (the Counting Steps, B-12), part a.
// Runs on a runner by apply-39.yml because game.js (100 kB) and puzzleArt.js
// (46 kB) cannot be written through the contents API.
import { readFileSync, writeFileSync } from 'node:fs';

const EDITS = {
  'src/game/game.js': [
    [
      "import { phonemeSay } from './phonics.js';",
      "import { phonemeSay } from './phonics.js';\nimport { countWord } from './numbers.js';",
    ],
    [
      "    const sounds = (def.sequence ?? []).map((id) => phonemeSay(id)).filter(Boolean);",
      "    const speak = def.kind === 'crossing' ? countWord : phonemeSay;\n" +
      "    const sounds = (def.sequence ?? []).map((id) => speak(id)).filter(Boolean);",
    ],
    [
      "      const phoneme = def.kind === 'blend' ? phonemeSay(stone.id) : null;\n" +
      "      if (phoneme) this.voice.say(phoneme, { interrupt: true });\n" +
      "      else this.audio.chime(Math.min(4, next));",
      "      const spoken = def.kind === 'blend' ? phonemeSay(stone.id)\n" +
      "        : def.kind === 'crossing' ? countWord(stone.id) : null;\n" +
      "      if (spoken) this.voice.say(spoken, { interrupt: true });\n" +
      "      else this.audio.chime(Math.min(4, next));",
    ],
    [
      "    const tappedSound = def.kind === 'blend' ? phonemeSay(stone.id) : null;",
      "    const tappedSound = def.kind === 'blend' ? phonemeSay(stone.id)\n" +
      "      : def.kind === 'crossing' ? countWord(stone.id) : null;",
    ],
  ],

  'src/world/puzzleArt.js': [
    [
      "  else if (def.kind === 'blend') mechanism = buildPatternLift(island, def, accent);",
      "  else if (def.kind === 'blend') mechanism = buildPatternLift(island, def, accent);\n" +
      "  // The counting crossing is the count gate's brook, built one stone at a\n" +
      "  // time: every number the child zaps raises the next sleeping stone.\n" +
      "  else if (def.kind === 'crossing') mechanism = buildCountCrossing(island, def, accent, palette);",
    ],
    [
      "  let risen = 0;\n" +
      "  let target = 0;\n" +
      "  return {\n" +
      "    group: root,\n" +
      "    water,\n" +
      "    open(animate) {\n" +
      "      target = 1;\n" +
      "      if (!animate) risen = 1;\n" +
      "    },",
      "  let risen = 0;\n" +
      "  let target = 0;\n" +
      "  return {\n" +
      "    group: root,\n" +
      "    water,\n" +
      "    // Counting progress: each number the child zaps raises one more stone.\n" +
      "    applyStep(count) {\n" +
      "      target = Math.max(0, Math.min(stones.length, count)) / stones.length;\n" +
      "    },\n" +
      "    // Risen stones are solid ground; the water around them is not.\n" +
      "    surfaceAt(wx, wz) {\n" +
      "      const dx = wx - (island.zone.origin.x + def.at.x);\n" +
      "      const dz = wz - (island.zone.origin.z + def.at.z);\n" +
      "      const cos = Math.cos(base.rotation.y);\n" +
      "      const sin = Math.sin(base.rotation.y);\n" +
      "      const lx = dx * cos - dz * sin;\n" +
      "      const lz = dx * sin + dz * cos;\n" +
      "      for (const stone of stones) {\n" +
      "        if (stone.position.y < 0.2) continue;\n" +
      "        if (Math.hypot(lx - stone.position.x, lz - stone.position.z) <= 0.95) {\n" +
      "          return gy + stone.position.y + 0.13;\n" +
      "        }\n" +
      "      }\n" +
      "      return null;\n" +
      "    },\n" +
      "    open(animate) {\n" +
      "      target = 1;\n" +
      "      if (!animate) risen = 1;\n" +
      "    },",
    ],
  ],
};

let files = 0;
for (const [path, pairs] of Object.entries(EDITS)) {
  let src = readFileSync(path, 'utf8');
  for (const [from, to] of pairs) {
    if (!src.includes(from)) throw new Error(`${path}: anchor not found: ${from.split('\n')[0].slice(0, 70)}`);
    src = src.replace(from, to);
  }
  writeFileSync(path, src);
  files += 1;
  console.log(`edited ${path}`);
}
console.log(`apply-39a: ${files} files edited`);
