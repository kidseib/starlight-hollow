import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { ANIMAL_PICTURES, hasAnimalPicture, paintAnimal } from '../src/world/animalArt.js';
import { hasIconPicture } from '../src/world/iconArt.js';
import { WORLD_PUZZLES } from '../src/game/worldPuzzles.js';
import { ZONES } from '../src/content.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

// The borrowed pictures B-09 replaced. None of these may sit on an icon pad.
const BORROWED_ANIMALS = ['🐶', '🐱', '🐸', '🐝', '🦋', '🐞', '🐟', '🐠', '🐢', '🦀', '🦉', '🐤'];

function iconPads(source) {
  return [...source.matchAll(/kind: 'icon', text: '([^']+)'/g)].map((m) => m[1]);
}

function pictureGlyphs(source) {
  return [...source.matchAll(/kind: 'picture', picture: '([^']+)'/g)].map((m) => m[1]);
}

test('every animal picture a pad asks for is painted', () => {
  assert.ok(ANIMAL_PICTURES.length >= 9, 'the animal set stays a real set');
  for (const name of ANIMAL_PICTURES) {
    assert.equal(hasAnimalPicture(name), true, `${name} has a painter`);
    assert.equal(hasAnimalPicture(`${name}-nope`), false, 'unknown names are not claimed');
  }
  const used = [
    ...pictureGlyphs(read('src/content.js')),
    ...pictureGlyphs(read('src/game/worldPuzzles.js')),
  ];
  assert.ok(used.length >= 14, `picture pads exist (${used.length})`);
  for (const name of used) assert.ok(hasAnimalPicture(name) || hasIconPicture(name), `${name} is painted`);
});

test('no animal pad borrows the platform emoji font any more', () => {
  for (const path of ['src/content.js', 'src/game/worldPuzzles.js']) {
    const borrowed = iconPads(read(path)).filter((text) => BORROWED_ANIMALS.includes(text));
    assert.deepEqual(borrowed, [], `${path} still shows ${borrowed.join(' ')}`);
  }
});

test('the animal pads in the live data are the painted ones, with stable keys', () => {
  const stations = ZONES.flatMap((zone) => zone.stations ?? []);
  const memory = stations.filter((s) => s.type === 'memory');
  assert.ok(memory.length >= 2, 'there are memory stations to check');
  for (const station of memory) {
    for (const key of station.answerKeys) {
      const pad = station.pads.find((p) => (p.key ?? p.text) === key);
      assert.ok(pad, `${station.id}: answer ${key} has a pad`);
    }
    for (const pad of station.pads.filter((p) => p.kind === 'picture')) {
      assert.ok(pad.key, `${station.id}: every picture pad carries its key`);
      assert.ok(hasAnimalPicture(pad.picture) || hasIconPicture(pad.picture), `${station.id}: ${pad.picture} is painted`);
    }
  }
  const listening = WORLD_PUZZLES.find((p) => p.kind === 'sound');
  assert.deepEqual(
    listening.choices.map((c) => c.glyph.kind),
    ['picture', 'picture', 'picture'],
    'the sound-matching path asks with painted friends'
  );
  // The answer is still the frog, by id; the art change never moved the answer.
  assert.equal(listening.answer, 'frog');
});

test('the painter draws every animal without needing a real canvas', () => {
  const calls = [];
  const stub = new Proxy(
    {
      canvas: {},
      save() {},
      restore() {},
      translate() {},
      scale() {},
      rotate() {},
      setLineDash() {},
      quadraticCurveTo() {},
      bezierCurveTo() {},
      beginPath() {},
      closePath() {},
      moveTo() {},
      lineTo() {},
      ellipse() {},
      arc() {},
      rect() {},
      clip() {},
      fill() {
        calls.push('fill');
      },
      stroke() {
        calls.push('stroke');
      },
      fillRect() {
        calls.push('fillRect');
      },
    },
    {
      set(target, key, value) {
        target[key] = value;
        return true;
      },
    }
  );
  for (const name of ANIMAL_PICTURES) {
    calls.length = 0;
    paintAnimal(stub, name);
    assert.ok(calls.length >= 3, `${name} paints real shapes (${calls.length})`);
  }
  // A missing painter must never crash a running game.
  assert.doesNotThrow(() => paintAnimal(stub, 'unicorn'));
});

test('picture pads are textured by the painter, not by emoji text', () => {
  const textures = read('src/world/textures.js');
  assert.ok(/import \{ paintAnimal, hasAnimalPicture \} from '\.\/animalArt\.js'/.test(textures), 'textures imports the animal painter');
  assert.ok(
    /kind === 'picture'[\s\S]{0,420}paintPicture\(ctx, spec\.picture/.test(textures),
    'the picture branch paints through the picture chooser'
  );
  assert.ok(
    !/kind === 'picture'[\s\S]{0,420}drawEmoji/.test(textures),
    'the picture branch does not fall back to emoji'
  );
});
