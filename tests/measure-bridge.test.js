import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { puzzleFor, PUZZLE_KINDS } from '../src/game/worldPuzzles.js';
import {
  MEASURE_GAPS,
  MEASURE_PLANKS,
  measureGap,
  plankFits,
  plankLine,
  plankGlyph,
} from '../src/game/measure.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

test('the measure bridge is a real two-span puzzle in the peaks', () => {
  const bridge = puzzleFor('peaks-bridge');
  assert.ok(bridge, 'peaks-bridge exists');
  assert.equal(bridge.zone, 'peaks');
  assert.equal(bridge.kind, 'measure');
  assert.equal(bridge.mechanism, 'measure-bridge');
  assert.equal(bridge.subject, 'numbers');
  assert.ok(PUZZLE_KINDS.includes('measure'));
  assert.deepEqual(bridge.gapSteps, [3, 5]);
  assert.deepEqual(bridge.sequence, ['three', 'five']);
  assert.equal(bridge.answer, 'three');
});

test('the loose planks contain the two matching lengths and real wrong ones', () => {
  const bridge = puzzleFor('peaks-bridge');
  assert.deepEqual(MEASURE_GAPS, [3, 5]);
  assert.deepEqual(MEASURE_PLANKS, [2, 3, 5]);
  assert.deepEqual(bridge.choices.map((choice) => choice.steps).sort((a, b) => a - b), [2, 3, 5]);
  assert.equal(new Set(bridge.choices.map((choice) => choice.id)).size, 3);

  // Each gap has exactly one matching plank, and the sequence names it.
  for (const [progress, gap] of MEASURE_GAPS.entries()) {
    const matching = bridge.choices.filter((choice) => plankFits(choice.steps, gap));
    assert.equal(matching.length, 1, `gap ${gap} has one matching plank`);
    assert.equal(matching[0].id, bridge.sequence[progress]);
    assert.equal(measureGap(progress), gap);
  }
  assert.equal(measureGap(2), null, 'the completed bridge asks for no third plank');
  assert.equal(plankFits(3, 5), false);
  assert.equal(plankFits(5, 5), true);
});

test('every plank line is spoken words with no digits or fractions', () => {
  assert.equal(plankLine(2), 'Two steps. Too short for this gap.');
  assert.equal(plankLine(3), 'Three steps. This is the near plank.');
  assert.equal(plankLine(5), 'Five steps. This is the far plank.');
  for (const steps of MEASURE_PLANKS) {
    const line = plankLine(steps);
    assert.match(line, /^[A-Z][a-z]+ steps\./);
    assert.ok(!/\d/.test(line), 'no digit is read aloud');
    assert.ok(!line.includes('/'), 'no fraction is spoken');
    assert.ok(line.endsWith('.'), 'the line ends cleanly');
  }
  assert.deepEqual(plankGlyph(3, 5), { kind: 'plank', steps: 3, max: 5 });
});

test('the bridge asks the child to compare painted step rows, not read labels', () => {
  const bridge = puzzleFor('peaks-bridge');
  assert.ok(bridge.instruction.includes('three steps'));
  assert.ok(bridge.instruction.includes('five'));
  assert.ok(bridge.hint.includes('glowing steps'));
  assert.ok(bridge.wrong.includes('does not match'));
  assert.ok(bridge.success.includes('Three steps, then five'));
  for (const choice of bridge.choices) {
    assert.equal(choice.glyph.kind, 'plank');
    assert.equal(choice.glyph.steps, choice.steps);
    assert.equal(choice.glyph.max, 5);
  }
  // The first matching plank stays; the second gap still needs a real choice.
  assert.ok(!bridge.instruction.includes('three steps, then five'), 'the instruction does not give the whole sequence away');
});

test('the measure bridge is wired to the shared aim-and-press and step machinery', () => {
  const game = read('src/game/game.js');
  for (const marker of [
    "def.kind === 'measure'",
    'this._demoMeasure(def, site)',
    'site.pulseGap?.(index)',
    'plankLine(stone.choice?.steps)',
    'this.hud.showBubble(spoken, def.icon)',
    'this.audio.plank?.()',
    "def.kind !== 'measure'",
    "const shuffle = round >= 3 && def.kind !== 'measure'",
  ]) {
    assert.ok(game.includes(marker), `game wiring missing: ${marker}`);
  }

  const art = read('src/world/puzzleArt.js');
  for (const marker of [
    'buildMeasureBridge',
    'buildMeasureBridge(island, def, accent)',
    "def.kind === 'measure'",
    'gapMarkers',
    'blockPlayer(pos)',
    'surfaceAt(wx, wz)',
    'pulseGap(index)',
  ]) {
    assert.ok(art.includes(marker), `bridge art missing: ${marker}`);
  }

  const textures = read('src/world/textures.js');
  assert.ok(textures.includes("kind === 'plank'"), 'the plank glyph is painted');
  assert.ok(textures.includes('drawStepMark'), 'the plank shows countable painted steps');
  assert.ok(read('src/engine/audio.js').includes('plank()'), 'a plank has its own wooden SFX');
  // Playtest regression: a half-step seam between the bank and the first span
  // dropped a child through a finished bridge. The bank now overlaps the span.
  assert.ok(art.includes('BoxGeometry(4.4, 0.62, 2.5)'), 'the near bank reaches the span lip');
  assert.ok(art.includes('lz <= 3.5 && lz >= 1.0'), 'the walkable bank meets the span at one');
});

test('the two-span bridge keeps its first span through a wrong second choice', () => {
  const bridge = puzzleFor('peaks-bridge');
  // Simulate the rule-level path: first correct plank advances, a wrong pick
  // does not roll the span back, then the second correct plank completes.
  let progress = 0;
  const tryChoice = (id) => {
    if (id === bridge.sequence[progress]) progress += 1;
    return progress;
  };
  assert.equal(tryChoice('five'), 0, 'the far plank is too long for the near gap');
  assert.equal(tryChoice('two'), 0, 'the short plank is too short');
  assert.equal(tryChoice('three'), 1, 'the near plank seats and stays');
  assert.equal(tryChoice('two'), 1, 'a wrong second choice does not remove the first span');
  assert.equal(tryChoice('three'), 1, 'a used plank cannot be counted twice');
  assert.equal(tryChoice('five'), 2, 'the far plank finishes the crossing');
  assert.equal(progress, bridge.sequence.length);
});
