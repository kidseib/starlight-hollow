import test from 'node:test';
import assert from 'node:assert/strict';
import * as THREE from 'three';
import { Game } from '../src/game/game.js';
import { ZONE_BY_ID } from '../src/content.js';
import { puzzleFor } from '../src/game/worldPuzzles.js';

function guideGame(zoneId = 'grove') {
  const zone = ZONE_BY_ID[zoneId];
  const spoken = [];
  const pointed = [];
  const game = Object.assign(Object.create(Game.prototype), {
    state: 'play', transitioning: false, _chainToken: 0,
    currentZoneId: zoneId,
    islands: new Map([[zoneId, { zone, stations: [], portals: [] }]]),
    player: { position: new THREE.Vector3(zone.origin.x, 0, zone.origin.z) },
    objectiveSpeech: 'Explore this island.',
    solvedPuzzles: new Set(), puzzleMisses: new Map(), puzzleSites: new Map(),
    starberries: {},
    hud: { showBubble() {} },
    voice: { say(line) { spoken.push(line); } },
    companion: { pointAt(target) { pointed.push(target); return true; } },
  });
  return { game, spoken, pointed };
}

test('the help button repeats a nearby active sign instead of a vague goal', () => {
  const { game, spoken } = guideGame();
  let repeated = 0;
  game.islands.get('grove').stations = [{ active: true, solved: false, repeatPrompt() { repeated++; } }];
  game.speakObjective();
  assert.equal(repeated, 1);
  assert.deepEqual(spoken, []);
});

test('away from a sign, Pip points toward the next activity and gives a spoken action', () => {
  const { game, spoken, pointed } = guideGame();
  game.islands.get('grove').stations = [{
    active: false, solved: false, center: new THREE.Vector3(5, 2, 4), distanceTo() { return 6; },
  }];
  game.speakObjective();
  assert.equal(pointed.length, 1);
  assert.match(spoken[0], /follow pip.*glowing sign/i);
  assert.match(spoken[0], /listen.*zap/i);
});

test('near an island gate, Pip repeats its real question and then its hint after a miss', () => {
  const { game, spoken } = guideGame();
  const def = puzzleFor('grove-bramble');
  game.player.position.set(ZONE_BY_ID.grove.origin.x + def.at.x, 0,
    ZONE_BY_ID.grove.origin.z + def.at.z);
  game.puzzleSites.set(def.id, { centerWorld: () => new THREE.Vector3(2, 2, 2) });
  game.speakObjective();
  assert.equal(spoken[0], def.instruction);
  game.puzzleMisses.set(def.id, 1);
  game.speakObjective();
  assert.equal(spoken[1], def.hint);
});
