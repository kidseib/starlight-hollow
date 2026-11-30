import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { HUD_CHIP_BUDGET, PERSISTENT_CHIPS, chipPlan, goalProgress, pipSlots } from '../src/ui/hud.js';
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
  // The four are painted, not borrowed from a platform emoji font: a chip a
  // child must read by shape cannot turn into a tofu box on a device.
  const start = html.indexOf('<div class="hud-top">');
  const end = html.indexOf('<div id="crosshair"');
  const hudMarkup = html.slice(start, end);
  assert.ok(!hudMarkup.includes('🔊'), 'the help button is a drawn speaker, not an emoji');
  assert.ok(!hudMarkup.includes('<span class="ico">✨</span>'), 'the sparkle chip is painted');
  assert.ok(hudMarkup.includes('id="sparkle-icon"'), 'sparkles have a painted icon');
  assert.ok(hudMarkup.includes('<svg viewBox="0 0 24 24"'), 'the help speaker is inline SVG');
  assert.ok(hudMarkup.includes('id="tool-icon"') && hudMarkup.includes('id="goal-icon"'), 'tool and goal icons are images');
  const hud = read('src/ui/hud.js');
  assert.ok(hud.includes("shapeDataUrl('star'"), 'the sparkle icon is painted by the shape painter');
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

test('the basket takes the tool slot, so four chips stay four chips', () => {
  assert.deepEqual(chipPlan(0), PERSISTENT_CHIPS);
  assert.equal(chipPlan(3).length, HUD_CHIP_BUDGET);
  assert.ok(chipPlan(3).includes('chip-bundles'));
  assert.ok(!chipPlan(3).includes('chip-tool'));
  assert.deepEqual(chipPlan(-2), PERSISTENT_CHIPS, 'a negative basket is empty');
});

test('goal progress is a count of lit objects, clamped to the row', () => {
  assert.deepEqual(goalProgress('berry', 2, 5), { kind: 'berry', lit: 2, total: 5 });
  assert.deepEqual(goalProgress('sign', 99, 3), { kind: 'sign', lit: 3, total: 3 });
  assert.deepEqual(goalProgress('ornament', -4, 6), { kind: 'ornament', lit: 0, total: 6 });
  assert.deepEqual(goalProgress('', 2, 5), { kind: '', lit: 2, total: 5 });
  assert.deepEqual(goalProgress('berry', 2, 0), { kind: 'berry', lit: 0, total: 0 });
});

test('the goal chip carries its progress as pips, and no goal string is a fraction', () => {
  const html = read('index.html');
  assert.ok(html.includes('id="goal-pips"'), 'the goal row exists');
  assert.ok(html.includes('class="goal-pips hidden"'), 'it starts hidden until there is progress');
  const game = read('src/game/game.js');
  const start = game.indexOf('_updateGoal()');
  const end = game.indexOf('_updateAim()', start);
  const body = game.slice(start, end);
  const goals = body.split('\n').filter((line) => /^\s*goal = /.test(line));
  assert.ok(goals.length >= 6, 'the goal builder is present');
  for (const line of goals) {
    assert.ok(!/\bof\b/.test(line.replace(/\$\{[^}]*\}/g, '')), `no fraction in: ${line.trim()}`);
    assert.ok(!/\p{Extended_Pictographic}/u.test(line), `no emoji prefix in: ${line.trim()}`);
  }
  assert.ok(body.includes('setGoalProgress('), 'the goal pips are driven from world state');
});

test('a hidden chip is actually not drawn', () => {
  const css = read('src/style.css');
  assert.ok(/\.chip\.hidden\s*\{[^}]*display:\s*none/.test(css), 'the chip rule must beat `.chip { display }`');
  assert.ok(/\.goal-pips\.hidden\s*\{[^}]*display:\s*none/.test(css), 'an empty goal row is hidden too');
});

test('the basket hides the tool chip while it is carrying bundles', () => {
  const hud = read('src/ui/hud.js');
  assert.ok(hud.includes("this.toolChip?.classList.toggle('hidden', total > 0)"), 'the tool slot yields to the basket');
  assert.ok(hud.includes("this.bundleChip.classList.toggle('hidden', total === 0)"), 'an empty basket stays hidden');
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
