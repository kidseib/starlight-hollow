import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { ICON_PICTURES, hasIconPicture, paintIcon } from '../src/world/iconArt.js';
import { hasAnimalPicture } from '../src/world/animalArt.js';
import { ZONES } from '../src/content.js';
import { WORLD_PUZZLES } from '../src/game/worldPuzzles.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const painted = (name) => hasAnimalPicture(name) || hasIconPicture(name);

function pictureGlyphs(source) {
  return [...source.matchAll(/kind: 'picture', picture: '([^']+)'/g)].map((m) => m[1]);
}

test('every small picture a pad can ask for has a painter', () => {
  assert.ok(ICON_PICTURES.length >= 17, `the icon set stays a real set (${ICON_PICTURES.length})`);
  for (const name of ICON_PICTURES) {
    assert.equal(hasIconPicture(name), true, `${name} has a painter`);
  }
  assert.equal(hasIconPicture('turtle'), false, 'the icon module does not claim animals');
  assert.equal(hasIconPicture('nope'), false, 'unknown names are not claimed');
  for (const name of [...pictureGlyphs(read('src/content.js')), ...pictureGlyphs(read('src/game/worldPuzzles.js'))]) {
    assert.ok(painted(name), `${name} is painted by one of the two brushes`);
  }
});

test('no pad, sign or pattern asks the platform emoji font any more', () => {
  for (const path of ['src/content.js', 'src/game/worldPuzzles.js']) {
    const source = read(path);
    assert.equal([...source.matchAll(/kind: 'icon'/g)].length, 0, `${path} has no glyph-icon spec`);
    assert.equal([...source.matchAll(/\bemoji:\s*'/g)].length, 0, `${path} has no emoji field`);
  }
  // The named six from HANDOFF, plus the rest that shared their pads.
  const everyIcon = [...pictureGlyphs(read('src/content.js')), ...pictureGlyphs(read('src/game/worldPuzzles.js'))];
  for (const name of ['moon', 'sun', 'leaf', 'hat', 'sock', 'eyes']) {
    assert.ok(everyIcon.includes(name), `${name} is painted somewhere a child can see it`);
  }
});

test('the live pad data resolves: every answer has a pad, every key is unique', () => {
  const stations = ZONES.flatMap((zone) => zone.stations ?? []);
  assert.ok(stations.length >= 20, `stations exist (${stations.length})`);
  // The same key derivation the pad object uses (src/world/pads.js).
  const padKey = (pad) => pad.key ?? pad.text ?? (pad.count !== undefined ? String(pad.count) : pad.shape ?? '');
  for (const station of stations) {
    const keys = station.pads.map(padKey);
    assert.equal(new Set(keys).size, keys.length, `${station.id}: pad keys are unique`);
    const expected = station.type === 'sequence' ? station.answerKeys : [...(station.answerKeys ?? [station.answerKey])];
    for (const key of expected) {
      assert.ok(keys.includes(key), `${station.id}: answer ${key} has a pad (${keys.join(', ')})`);
      const pad = station.pads.find((p) => padKey(p) === key);
      if (pad?.kind === 'picture') assert.ok(painted(pad.picture), `${station.id}: ${pad.picture} is painted`);
    }
  }
});

test('counting groups, sums and takes are made of painted pictures', () => {
  const stations = ZONES.flatMap((zone) => zone.stations ?? []);
  const groups = stations.flatMap((s) => s.pads.filter((p) => p.kind === 'group'));
  assert.ok(groups.length >= 5, `group pads exist (${groups.length})`);
  for (const group of groups) {
    assert.ok(group.picture, 'a group names its picture');
    assert.ok(painted(group.picture), `${group.picture} is painted`);
    assert.ok(Number(group.count) >= 1 && Number(group.count) <= 9, `${group.picture} group is countable`);
  }
  // The group's key is the number a child counts to, never an emoji string.
  for (const group of groups) assert.match(String(group.key), /^[0-9]$/);
  for (const zone of ZONES) {
    for (const station of zone.stations ?? []) {
      const sign = station.sign;
      if (!sign || !['group', 'sum', 'take'].includes(sign.kind)) continue;
      assert.ok(sign.picture, `${station.id}: the sign paints a picture`);
      assert.ok(painted(sign.picture), `${station.id}: ${sign.picture} is painted`);
    }
  }
});

test('the Humming Lift pattern asks with painted moon and star, by the same ids', () => {
  const lift = WORLD_PUZZLES.find((p) => p.kind === 'pattern');
  assert.ok(lift, 'the pattern puzzle exists');
  assert.deepEqual(lift.pattern.map((g) => g.picture), ['moon', 'star', 'moon', 'star', 'moon']);
  assert.deepEqual(lift.choices.map((c) => c.glyph.picture), ['star', 'moon', 'sun', 'leaf']);
  assert.deepEqual(lift.sequence, ['star', 'moon', 'star']);
  assert.equal(lift.answer, 'star');
  for (const choice of lift.choices) assert.ok(painted(choice.glyph.picture), `${choice.id} is painted`);
});

test('the icon painter draws every picture without a real canvas', () => {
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
      fill() { calls.push('fill'); },
      stroke() { calls.push('stroke'); },
      fillRect() { calls.push('fillRect'); },
      fillText() { calls.push('fillText'); },
    },
    {
      set(target, key, value) {
        target[key] = value;
        return true;
      },
    }
  );
  for (const name of ICON_PICTURES) {
    calls.length = 0;
    paintIcon(stub, name);
    assert.ok(calls.filter((c) => c === 'fill').length >= 1 || calls.length >= 3, `${name} paints real shapes`);
  }
  assert.doesNotThrow(() => paintIcon(stub, 'unicorn'));
});

test('glyph textures paint groups and sequences through the brushes', () => {
  const textures = read('src/world/textures.js');
  assert.ok(/import \{ paintIcon, hasIconPicture \} from '\.\/iconArt\.js'/.test(textures), 'textures imports the icon brush');
  assert.ok(/function paintPicture\(ctx, name, size, cx, cy\)/.test(textures), 'one place chooses the brush');
  assert.ok(
    /kind === 'group'[\s\S]{0,220}drawGrid\(ctx, spec\.picture/.test(textures),
    'a counting group is drawn from painted pictures'
  );
  assert.ok(
    !/function paintPicture[\s\S]{0,320}drawEmoji/.test(textures),
    'the picture chooser never borrows an emoji'
  );
  const groupBranch = textures.slice(textures.indexOf("kind === 'group'"), textures.indexOf("kind === 'mystery'"));
  assert.ok(!groupBranch.includes('drawEmoji'), 'no emoji survives in the group/sum/take/seq branches');
});

test('the cairn stair is a warm slab with an ink rim, not one grey cylinder', () => {
  const art = read('src/world/puzzleArt.js');
  const cairn = art.slice(art.indexOf('function buildNumberCairn'), art.indexOf('/**', art.indexOf('function buildNumberCairn')));
  assert.ok(cairn.length > 1500, 'the cairn builder is present');
  assert.ok(cairn.includes('rimMat'), 'the slab has a dark rim');
  assert.ok(/const slabMat = mat\(0xdcc79a/.test(cairn), 'the slab top is warm sandstone');
  assert.ok(cairn.includes('0xffe9bd'), 'the earned slab turns warm cream');
  assert.ok(!cairn.includes('0x747c7c'), 'the old grey slab colour is gone from the stair');
});
