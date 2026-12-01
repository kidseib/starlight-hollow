import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  STORY_ROUNDS, SIGHT_WORDS, firstStoryChoices, storyAnswer, storyComplete, storyLine,
  storyWrongChoices,
} from '../src/game/lesson.js';
import {
  WORLD_PUZZLES, PUZZLE_KINDS, dimmedChoices, puzzlesInZone,
} from '../src/game/worldPuzzles.js';
import { LINES, lineForText } from '../src/dialogue.js';

const read = (path) => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const story = WORLD_PUZZLES.find((p) => p.id === 'words-story');
const ids = (round) => round.choices.map((c) => c.id);

test('nine story pages cover every B-18 curriculum gap in order', () => {
  assert.equal(STORY_ROUNDS.length, 9);
  assert.deepEqual(STORY_ROUNDS.map((r) => r.id), [
    'set4-h', 'set5-ll', 'set6-x', 'set7-sh',
    'sight-the', 'sight-and', 'bond-ten', 'bond-twelve', 'place-fourteen',
  ]);
  // Sets 4–7: the first four pages are one grapheme from each set.
  assert.deepEqual(STORY_ROUNDS.slice(0, 4).map((r) => r.answer), ['h', 'll', 'x', 'sh']);
  // Sight words are whole words, never sounded out.
  assert.ok(SIGHT_WORDS.includes('the'));
  assert.ok(SIGHT_WORDS.includes('and'));
  // Bonds and place value: 10 + 10, 12 + 8 and one ten plus four ones.
  assert.deepEqual(STORY_ROUNDS.slice(6, 8).map((r) => r.answer), ['10', '8']);
  assert.equal(STORY_ROUNDS[8].answer, '14');
});

test('each page has four distinct spoken choices and exactly one right answer', () => {
  for (const round of STORY_ROUNDS) {
    assert.equal(round.choices.length, 4, `${round.id} has four stones`);
    assert.equal(new Set(ids(round)).size, 4, `${round.id} stones are distinct`);
    const answer = round.choices.filter((c) => c.id === round.answer);
    assert.equal(answer.length, 1, `${round.id} has exactly one answer`);
    for (const choice of round.choices) {
      assert.ok(choice.say && choice.say.trim(), `${round.id}/${choice.id} speaks when tapped`);
      assert.ok(choice.glyph?.kind, `${round.id}/${choice.id} has carved art`);
    }
    assert.ok(round.line.length > 20, `${round.id} asks a whole question`);
    assert.ok(round.success.length > 15, `${round.id} celebrates in a whole sentence`);
    assert.ok(round.page?.kind, `${round.id} paints the page`);
  }
});

test('the number pages are factually correct and never use fractions', () => {
  for (const round of STORY_ROUNDS.filter((r) => r.subject === 'numbers')) {
    assert.doesNotMatch(`${round.line} ${round.success}`, /[½¼¾]|fraction|\d\/\d/);
    if (round.page.kind === 'bond') {
      assert.equal(round.page.have + Number(round.answer), round.page.total, round.id);
      assert.ok(round.page.have > 0 && round.page.total <= 20);
    }
    if (round.page.kind === 'place') {
      assert.equal(round.page.tens * 10 + round.page.ones, Number(round.answer), round.id);
      assert.equal(round.page.tens, 1);
      assert.equal(round.page.ones, 4);
    }
    assert.ok(Number(round.answer) <= 20);
  }
  assert.equal(STORY_ROUNDS[6].page.have, 10);
  assert.equal(STORY_ROUNDS[6].page.total, 20);
  assert.equal(STORY_ROUNDS[7].page.have, 12);
});

test('story progress is monotonic and only completes after the ninth page', () => {
  assert.equal(storyAnswer(0), 'h');
  assert.equal(storyAnswer(1), 'll');
  assert.equal(storyAnswer(2), 'x');
  assert.equal(storyAnswer(3), 'sh');
  assert.equal(storyAnswer(6), '10');
  assert.equal(storyAnswer(7), '8');
  assert.equal(storyAnswer(8), '14');
  assert.equal(storyAnswer(9), null);
  assert.equal(storyComplete(8), false);
  assert.equal(storyComplete(9), true);
  assert.equal(storyLine(0), STORY_ROUNDS[0].line);
  assert.deepEqual(storyWrongChoices(1), ['ck', 'ss', 'ff']);
});

test('the story tree is a real puzzle in Storysong Glade with four fixed stones', () => {
  assert.ok(story, 'words-story is registered');
  assert.equal(story.zone, 'words');
  assert.equal(story.kind, 'lesson');
  assert.equal(story.subject, 'words');
  assert.equal(PUZZLE_KINDS.includes('lesson'), true);
  assert.equal(puzzlesInZone('words').filter((p) => p.kind === 'lesson').length, 2);
  assert.equal(puzzlesInZone('words').find((p) => p.id === 'words-library').rounds.length, 27);
  assert.equal(story.choices.length, 4);
  assert.deepEqual(story.choices.map((c) => [c.at.x, c.at.z]), [
    [29.8, 23.2], [32.6, 21.8], [35.4, 21.8], [38.2, 23.2],
  ]);
  // The initial stones are the first page; every later page is applied by the
  // site so a reopened tree starts on the first unanswered page, not page one.
  assert.deepEqual(firstStoryChoices().map((c) => c.id), ids(STORY_ROUNDS[0]));
  assert.equal(story.answer, STORY_ROUNDS[0].answer);
  assert.ok(story.travel && story.travel.length > 20);
});

test('the story travel sentence names Pip and the tree exactly once', () => {
  // The voice template already adds "Follow Pip to <title>." The travel field
  // must add only the invitation, or the baked clip repeats the whole sentence.
  const line = `Follow Pip to ${story.title}. ${story.travel ?? story.instruction}`;
  assert.equal((line.match(/Follow Pip/g) ?? []).length, 1, line);
  assert.equal((line.match(/Storykeeper's Tree/gi) ?? []).length, 1, line);
  assert.match(line, /Its pages are waiting\.$/);
});

test('narrowing a story page never dims its current answer', () => {
  for (let progress = 0; progress < STORY_ROUNDS.length; progress += 1) {
    const dim = dimmedChoices(story, 8, 'gentle', progress);
    assert.equal(dim.includes(storyAnswer(progress)), false, `page ${progress} keeps its answer tappable`);
    const wrong = storyWrongChoices(progress);
    assert.ok(dim.every((id) => wrong.includes(id)), `page ${progress} only dims wrong stones`);
    assert.ok(dim.length <= 3);
  }
});

test('the game wires each page to the real aim-and-zap handler and records its own subject', () => {
  const game = read('src/game/game.js');
  for (const marker of [
    "_firstLessonPage(def, site)",
    "const progress = Math.max(0, Math.min(def.rounds.length - 1, this.puzzleProgress.get(def.id) ?? 0));",
    'site.setRound?.(progress);',
    'site.roundIndex !== page',
    '(this.puzzleProgress.get(def.id) ?? 0) !== progress',
    '(this.puzzleProgress.get(def.id) ?? 0) !== index',
    'if (def.kind === \'lesson\') return this._answerLesson(def, site, stone)',
    '_answerLesson(def, site, stone)',
    'stone.id !== round.answer',
    'recordAttempt(this.learning, round.subject',
    'if (def.kind !== \'lesson\') this.learning = recordAttempt',
    'site.applyStep?.(next)',
    'site.setRound?.(index)',
    'this.puzzleRetryEpoch.set(def.id, (this.puzzleRetryEpoch.get(def.id) ?? 0) + 1)',
    'this.puzzleDemoLock.set(def.id, true)',
    'this.puzzleDemoLock.delete(def.id)',
    "def.kind === 'lesson' ? stone.choice?.say ?? null",
    "def.kind === 'lesson' ? def.rounds?.[progress]?.choices ?? [] : def.choices",
    "!['measure', 'rhythm', 'lesson'].includes(def.kind)",
  ]) {
    assert.ok(game.includes(marker), `game wiring missing: ${marker}`);
  }
  assert.ok(game.indexOf('site.applyStep?.(next)') < game.indexOf('this.hud.showBubble(round.success, def.icon)'));
});

test('the world builds a lantern tree, dynamic glyphs and the new page art', () => {
  const art = read('src/world/puzzleArt.js');
  for (const marker of [
    'buildStoryTree',
    "def.kind === 'lesson'",
    'setGlyph(glyph)',
    'this.faceMat.map = glyphTexture(glyph)',
    'paintPage(round)',
    'lightLanterns(total <= 9 ? answered : Math.ceil((answered / total) * 9))',
    'pageMat.map = glyphTexture(spec)',
    'new THREE.InstancedMesh',
    'new THREE.SphereGeometry(0.28',
    'flowerMesh.setMatrixAt',
    'const r = def.library ? 3.15 : 1.75;',
    'get roundIndex() { return roundIndex; },',
  ]) {
    assert.ok(art.includes(marker), `story-tree art missing: ${marker}`);
  }
  const textures = read('src/world/textures.js');
  for (const marker of ['drawBondFrame', 'drawPlaceBundle', "kind === 'bond'", "kind === 'place'"]) {
    assert.ok(textures.includes(marker), `page glyph missing: ${marker}`);
  }
  const icons = read('src/world/iconArt.js');
  for (const marker of ['function ear(', 'function book(', '  ear,', '  book,']) {
    assert.ok(icons.includes(marker), `story icon missing: ${marker}`);
  }
  for (const round of STORY_ROUNDS) {
    if (round.page.kind === 'picture') {
      assert.ok(['ear', 'book'].includes(round.page.picture), `${round.id} uses a real story icon`);
    }
  }
});

test('every story question, success and sight word resolves to baked speech', () => {
  for (const round of STORY_ROUNDS) {
    assert.ok(lineForText(round.line), `no line for ${round.id} question`);
    assert.ok(lineForText(round.success), `no line for ${round.id} success`);
    for (const choice of round.choices) {
      assert.ok(lineForText(choice.say), `no line for ${round.id}/${choice.id} tap`);
    }
  }
  for (const word of SIGHT_WORDS) assert.ok(lineForText(word), `no line for sight word ${word}`);
  assert.ok(LINES.some((line) => line.family === 'sight-word'));
  assert.ok(LINES.some((line) => line.family === 'puzzle-round' && line.text === STORY_ROUNDS[8].line));
});
