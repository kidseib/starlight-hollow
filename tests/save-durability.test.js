import test from 'node:test';
import assert from 'node:assert/strict';
import { writeSave, loadSave, exportSave, importSave, clearSave } from '../src/engine/save.js';

const key = 'starlight-hollow-save-v1';
let store;
test.beforeEach(() => {
  store = new Map();
  Object.defineProperty(globalThis, 'localStorage', {
    configurable: true,
    value: { getItem: k => store.get(k) ?? null, setItem: (k, v) => store.set(k, v), removeItem: k => store.delete(k) },
  });
});

test('a write the WebView silently drops is reported and the last save survives', () => {
  assert.equal(writeSave({ sparkles: 5, solved: ['grove-a'] }), true);
  const real = localStorage.setItem;
  localStorage.setItem = (k, v) => { if (k === key) return; real(k, v); };
  assert.equal(writeSave({ sparkles: 6 }), false);
  assert.deepEqual(loadSave().solved, ['grove-a']);
  assert.equal(loadSave().sparkles, 5);
});

test('a write that truncates the primary is repaired from the previous checkpoint', () => {
  writeSave({ sparkles: 5, solved: ['grove-a'] });
  const real = localStorage.setItem;
  localStorage.setItem = (k, v) => { real(k, k === key ? '{"sparkles":' : v); };
  assert.equal(writeSave({ sparkles: 6 }), false);
  const save = loadSave();
  assert.equal(save.sparkles, 5);
  assert.deepEqual(save.solved, ['grove-a']);
});

test('a save round-trips through one copyable line', () => {
  writeSave({ sparkles: 12, solved: ['grove-a', 'peaks-ab'], stars: { cove: true }, zone: 'cove' });
  const code = exportSave({ sparkles: 12, solved: ['grove-a', 'peaks-ab'], stars: { cove: true }, zone: 'cove' });
  assert.match(code, /^SH1\.[0-9a-f]{8}\.[A-Za-z0-9_-]+$/);
  const restored = importSave(code);
  assert.equal(restored.sparkles, 12);
  assert.deepEqual(restored.solved, ['grove-a', 'peaks-ab']);
  assert.deepEqual(restored.stars, { cove: true });
  assert.equal(restored.zone, 'cove');
  // Whitespace from a chat message or a note is forgiven.
  assert.equal(importSave(`  ${code}\n`).sparkles, 12);
});

test('a damaged or forged code is refused, and an import cannot invent progress', () => {
  const code = exportSave({ sparkles: 4, solved: ['grove-a'] });
  assert.equal(importSave(code.slice(0, -2)), null);
  assert.equal(importSave(code.replace(/^SH1\./, 'SH2.')), null);
  assert.equal(importSave('SH1.00000000.AAAA'), null);
  assert.equal(importSave(''), null);
  assert.equal(importSave(null), null);
  // A code rebuilt by hand with a valid digest still passes through the same
  // sanitiser as a save on disk: junk types are replaced and ids are deduped.
  const forged = exportSave({ sparkles: 'lots', solved: ['grove-a', 'grove-a'], stars: { cove: 'true' } });
  const restored = importSave(forged);
  assert.equal(restored.sparkles, 0);
  assert.deepEqual(restored.solved, ['grove-a']);
  assert.deepEqual(restored.stars, {});
  // Importing does not touch what is on disk until the game writes it.
  writeSave({ sparkles: 9 });
  importSave(code);
  assert.equal(loadSave().sparkles, 9);
  clearSave();
  assert.equal(loadSave(), null);
});

test('one thousand hostile saves never throw and always load a sane shape', () => {
  const junk = () => [null, true, false, 0, -1, 1e9, 'x', '', [], {}, { a: 1 }, [1, 2], 'starlight-hollow-save-v1', '{"', 0.5][Math.floor(Math.random() * 15)];
  const pick = () => (Math.random() < 0.5 ? junk() : `${junk()}${Math.random()}`);
  for (let i = 0; i < 1000; i++) {
    const candidate = {
      sparkles: pick(), solved: pick(), stars: pick(), visited: pick(), scanned: pick(),
      learning: pick(), difficulty: pick(), secrets: pick(), gates: pick(), puzzles: pick(),
      bundles: pick(), gifts: pick(), arbor: pick(), wishes: pick(), zone: pick(), ended: pick(),
    };
    assert.doesNotThrow(() => writeSave(candidate));
    const save = loadSave();
    assert.equal(Number.isSafeInteger(save.sparkles), true);
    for (const field of ['solved', 'stars', 'visited', 'scanned', 'upgrades', 'shards', 'placed', 'secrets', 'gates', 'puzzles']) {
      assert.equal(typeof save[field], 'object');
      assert.notEqual(save[field], null);
    }
    assert.equal(typeof save.zone, 'string');
    assert.equal(typeof save.ended, 'boolean');
    assert.equal(typeof save.arbor, 'number');
    assert.equal(typeof save.wishes, 'number');
    for (const field of ['solved', 'visited', 'scanned', 'secrets', 'gates']) {
      assert.equal(save[field].every(id => typeof id === 'string'), true);
    }
  }
});
