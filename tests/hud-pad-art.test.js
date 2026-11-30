import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { HUD_CHIP_BUDGET, PERSISTENT_CHIPS, pipSlots } from '../src/ui/hud.js';
import { SHAPE_STYLE } from '../src/world/ornaments.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

test('the persistent HUD is four chips, and they are the four a child needs', () => {
  const html = read('index.html');
  const top = html.slice(html.indexOf('<div class="hud-top">'), html.indexOf('<div id="crosshair"'));
  const chips = [...top.matchAll(/<div class="chip([^"]*)" id="([^"]+)"/g)];
  const visible = chips.filter(([, cls]) => !/\bhidden\b/.test(cls)).map(([, , id]) => id);
  assert.equal(HUD_CHIP_BUDGET, 4);
  assert.equal(visible.length, 4, `visible chips: ${visible.join(', ')}`);
  assert.deepEqual(visible.sort(), [...PERSISTENT_CHIPS].sort());
  for (const id of ['chip-stars', 'chip-zone', 'chip-controls']) {
    assert.ok(chips.some(([, cls, chipId]) => chipId === id && /\bhidden\b/.test(cls)), `${id} must start hidden`);
  }
});

test('treasure progress is a row of growing buds, never a 0/13 counter', () => {
  const html = read('index.html');
  assert.ok(html.includes('id="disc-pips"'), 'the pip row exists');
  assert.ok(!html.includes('id="discovery-count"'), 'the numeric counter is gone');
  assert.ok(!/>0\/13</.test(html), 'no bare fraction in the play HUD');
  assert.deepEqual(pipSlots(0, 13), Array(13).fill(false));
  assert.deepEqual(pipSlots(3, 13).filter(Boolean).length, 3);
  assert.equal(pipSlots(99, 4).filter(Boolean).length, 4, 'never lights more buds than exist');
});

test('every pad sits on one painter-drawn slab', () => {
  const pads = read('src/world/pads.js');
  assert.ok(/import \{ paintShape \} from '\.\/ornaments\.js'/.test(pads), 'pads use the shape painter');
  assert.ok(pads.includes("paintShape(canvas.getContext('2d'), 'pad', 256)"), 'the slab comes from paintShape');
  assert.ok(!pads.includes('CircleGeometry(0.83'), 'the flat primitive backing is gone');
  assert.equal(typeof SHAPE_STYLE.pad, 'object', 'the painter knows the pad shape');
});

test('decorative emoji are gone from letter/word pads and market cards', () => {
  for (const path of ['src/game/worldPuzzles.js', 'src/content.js', 'src/world/textures.js']) {
    assert.ok(!/marker:\s*'/.test(read(path)), `${path} still carries marker emoji`);
  }
  const shop = read('src/game/shop.js');
  assert.ok(!/\bicon:\s*'/.test(shop), 'shop cards carry no emoji icon field');
  assert.ok(!/\p{Extended_Pictographic}/u.test(shop.replace(/\/\*[\s\S]*?\*\//g, '')), 'shop cards carry no emoji');
  const hud = read('src/ui/hud.js');
  assert.ok(hud.includes("shapeDataUrl('star'"), 'the purse icon is painted');
  const shopMarkup = hud.slice(hud.indexOf('_renderShop('), hud.indexOf('hideShop()'));
  assert.ok(shopMarkup.length > 500, 'the shop renderer is present');
  assert.ok(!/\p{Extended_Pictographic}/u.test(shopMarkup), 'no emoji price or owned badge');
});

test('animal picture pads are painted, not borrowed', () => {
  // B-09's remainder is finished: the friends on the sound-matching path and
  // the memory pads are drawn by `animalArt.js` and share one look everywhere.
  const puzzles = read('src/game/worldPuzzles.js');
  const pictures = [...puzzles.matchAll(/kind: 'picture', picture: '([^']+)'/g)].map((m) => m[1]);
  const animals = ['frog', 'bird', 'owl', 'dog', 'cat', 'bee', 'butterfly', 'ladybug', 'fish', 'turtle', 'crab'];
  assert.deepEqual(
    pictures.filter((name) => animals.includes(name)),
    ['frog', 'bird', 'owl'],
    'the listening path asks with painted friends'
  );
  const art = read('src/world/animalArt.js');
  for (const name of pictures.filter((n) => animals.includes(n))) {
    assert.ok(art.includes(`function ${name}(ctx)`), `${name} has a painter`);
  }
});

test('the hub garden merges each posy cluster instead of drawing every petal', () => {
  const garden = read('src/world/garden.js');
  assert.ok(/import \{ mergeStatic \} from '\.\/staticMerge\.js'/.test(garden), 'the garden uses the merger');
  assert.ok(/for \(const cluster of this\.posyClusters\) \{\s*mergeStatic\(cluster/.test(garden), 'each posy cluster is merged as a unit');
  // The cluster is what the save toggles, so merging inside it keeps the state.
  assert.ok(/this\.posyClusters\.forEach\(\(cluster/.test(garden), 'gift state still toggles whole clusters');
});
