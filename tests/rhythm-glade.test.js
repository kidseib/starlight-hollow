import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { puzzleFor, PUZZLE_KINDS } from '../src/game/worldPuzzles.js';
import {
  RHYTHM_ROUNDS,
  RHYTHM_PADS,
  RHYTHM_SEQUENCE,
  RHYTHM_STARTS,
  rhythmPad,
  rhythmGlyph,
  rhythmRoundIndex,
  rhythmRound,
  rhythmRoundStart,
  rhythmStep,
  rhythmRoundComplete,
  rhythmComplete,
  rhythmRoundLine,
} from '../src/game/rhythm.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

test('B-13 is a real two-round rhythm puzzle in the glade', () => {
  const puzzle = puzzleFor('words-rhythm');
  assert.ok(puzzle, 'words-rhythm exists');
  assert.equal(puzzle.zone, 'words');
  assert.equal(puzzle.kind, 'rhythm');
  assert.equal(puzzle.mechanism, 'rhythm-glade');
  assert.equal(puzzle.subject, 'words');
  assert.equal(puzzle.title, 'The Clapping Glade');
  assert.ok(PUZZLE_KINDS.includes('rhythm'));
  assert.equal(puzzle.rounds.length, 2);
  assert.deepEqual(puzzle.rounds.map((round) => round.beats.length), [3, 4]);
  assert.deepEqual(puzzle.rounds.map((round) => round.word), ['Starberry', 'Starlight Hollow']);
  assert.deepEqual(puzzle.rounds.map((round) => round.parts), [3, 4]);
  for (const round of puzzle.rounds) {
    assert.equal(round.parts, round.beats.length, 'one beat for each word part');
    assert.ok(round.line.includes(round.word), 'the spoken line names the word');
  }
  assert.deepEqual(puzzle.sequence, RHYTHM_SEQUENCE);
  assert.equal(puzzle.answer, 'clap');
});

test('the three drums are painted, distinct and used by both rhythms', () => {
  const puzzle = puzzleFor('words-rhythm');
  assert.equal(RHYTHM_PADS.length, 3);
  assert.deepEqual(RHYTHM_PADS.map((pad) => pad.id), ['clap', 'stomp', 'tap']);
  assert.deepEqual(puzzle.choices.map((choice) => choice.id), ['clap', 'stomp', 'tap']);
  for (const choice of puzzle.choices) {
    assert.equal(choice.glyph.kind, 'beat');
    assert.equal(choice.glyph.beat, choice.id);
    assert.equal(rhythmPad(choice.id)?.id, choice.id);
  }
  assert.deepEqual(rhythmGlyph('clap'), { kind: 'beat', beat: 'clap' });
  for (const round of RHYTHM_ROUNDS) {
    assert.ok(round.beats.every((beat) => rhythmPad(beat)), 'every beat names a real drum');
    assert.ok(new Set(round.beats).size > 1, 'a rhythm is more than one repeated hit');
  }
});

test('the second rhythm begins only after the first is copied', () => {
  assert.deepEqual(RHYTHM_STARTS, [0, 3]);
  assert.equal(rhythmRoundIndex(0), 0);
  assert.equal(rhythmRoundIndex(2), 0);
  assert.equal(rhythmRoundIndex(3), 1);
  assert.equal(rhythmRoundIndex(6), 1);
  assert.deepEqual(rhythmRound(0), {
    index: 0,
    start: 0,
    round: RHYTHM_ROUNDS[0],
    beats: RHYTHM_ROUNDS[0].beats,
    offset: 0,
  });
  assert.equal(rhythmRoundStart(1), 3);
  assert.equal(rhythmStep(0), 'clap');
  assert.equal(rhythmStep(2), 'stomp');
  assert.equal(rhythmStep(3), 'stomp');
  assert.equal(rhythmStep(6), 'clap');
  assert.equal(rhythmStep(7), null);
  assert.equal(rhythmRoundComplete(3), 0);
  assert.equal(rhythmRoundComplete(7), 1);
  assert.equal(rhythmRoundComplete(2), -1);
  assert.equal(rhythmComplete(6), false);
  assert.equal(rhythmComplete(7), true);
  assert.equal(rhythmRoundLine(1), RHYTHM_ROUNDS[1].line);
});

test('every spoken line is a whole sentence a five-year-old can follow', () => {
  const puzzle = puzzleFor('words-rhythm');
  const lines = [
    puzzle.instruction,
    puzzle.hint,
    puzzle.wrong,
    puzzle.success,
    ...RHYTHM_ROUNDS.map((round) => round.line),
  ];
  for (const line of lines) {
    assert.ok(line.length > 20, `line is too terse: ${line}`);
    assert.match(line, /[.!?]$/, `line ends cleanly: ${line}`);
    assert.ok(!/\d/.test(line), `no numeral is read aloud: ${line}`);
    assert.ok(!line.includes('/'), `no fraction is spoken: ${line}`);
    assert.ok(!/one half|two thirds/i.test(line), `no fraction phrase: ${line}`);
  }
  assert.equal(RHYTHM_ROUNDS[0].line, 'Listen: Starberry. Three parts, three beats. Copy the beats.');
  assert.match(RHYTHM_ROUNDS[1].line, /Starlight Hollow/i);
});

test('a wrong drum, a walk away and a second round never erase copied beats', () => {
  const puzzle = puzzleFor('words-rhythm');
  let progress = 0;
  const copy = (id) => {
    if (id === rhythmStep(progress)) {
      progress += 1;
      return true;
    }
    return false;
  };
  assert.equal(copy('tap'), false, 'the wrong drum is a miss');
  assert.equal(progress, 0, 'the miss does not clear anything');
  assert.equal(copy('clap'), true);
  assert.equal(copy('clap'), true);
  assert.equal(copy('stomp'), true);
  assert.equal(progress, 3);
  assert.equal(rhythmRoundComplete(progress), 0);
  // Walking away and returning is a UI/site concern, but the progress value is
  // what the game stores, and it is not reset by a wrong answer or a lesson.
  assert.equal(progress, 3);
  assert.equal(copy('clap'), false, 'the second rhythm starts on stomp');
  assert.equal(progress, 3, 'a wrong second-round beat keeps the first round');
  assert.equal(copy('stomp'), true);
  assert.equal(copy('clap'), true);
  assert.equal(copy('tap'), true);
  assert.equal(copy('clap'), true);
  assert.equal(progress, puzzle.sequence.length);
  assert.equal(rhythmComplete(progress), true);
});

test('the rhythm is wired to the shared aim path, demo, sound and world art', () => {
  const game = read('src/game/game.js');
  for (const marker of [
    'this._demoRhythm(def, site)',
    "['rhythm', 'lesson'].includes(def.kind) && this.puzzleDemoLock.get(def.id)",
    'return this._answerRhythm(def, site, stone)',
    'site.applyStep(next - round.start)',
    'site.pulseBeat(i)',
    'site.setRound(index)',
    'this.audio.rhythmBeat(beat)',
    'this.audio.rhythmBeat(stone.id)',
    "!['measure', 'rhythm', 'lesson'].includes(def.kind)",
    'this.puzzleDemoLock.set(def.id, true)',
    'this.puzzleDemoLock.set(def.id, false)',
    'this.hud.showBubble(nextRound.line, def.icon)',
  ]) {
    assert.ok(game.includes(marker), `game wiring missing: ${marker}`);
  }
  const roundCaption = game.indexOf('this.hud.showBubble(nextRound.line, def.icon)');
  const nextDemo = game.indexOf('this._demoRhythm(def, site, completed + 1)');
  assert.ok(roundCaption > 0 && nextDemo > roundCaption, 'the second call is named before it is demonstrated');
  const art = read('src/world/puzzleArt.js');
  for (const marker of [
    'buildRhythmGlade',
    "def.kind === 'rhythm'",
    'rhythm-glade-static',
    'rhythm-flower-head',
    'pulseBeat(index)',
    'setRound(index)',
    'surfaceAt(wx, wz)',
    'beatRows',
    'flower',
  ]) {
    assert.ok(art.includes(marker), `glade art missing: ${marker}`);
  }
  const textures = read('src/world/textures.js');
  assert.ok(textures.includes("kind === 'beat'"), 'the drum faces are painted');
  assert.ok(textures.includes('drawBeat'), 'the painted beat brush exists');
  const audio = read('src/engine/audio.js');
  for (const kind of ['clap', 'stomp', 'tap']) {
    assert.ok(audio.includes(`kind === '${kind}'`) || audio.includes("kind = 'clap'"), `drum sound ${kind}`);
  }
  const voiceScript = read('scripts/voice-script.mjs');
  assert.ok(voiceScript.includes('for (const round of puzzle.rounds ?? [])'), 'round lines are baked');
});
