import test from 'node:test';
import assert from 'node:assert/strict';
import { reshuffledSlots } from '../src/game/choiceShuffle.js';

test('every choice moves to a unique existing slot, including a two-choice sign', () => {
  for (const count of [2, 3, 4, 5]) {
    const slots = Array.from({ length: count }, (_, index) => index);
    for (const roll of [0, 0.25, 0.75, 0.9999]) {
      const result = reshuffledSlots(slots, () => roll);
      assert.deepEqual([...result].sort(), slots);
      assert.ok(result.every((slot, index) => slot !== slots[index]));
    }
  }
});
