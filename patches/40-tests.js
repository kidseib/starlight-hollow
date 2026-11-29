
const TREE = 'words-cat';
const tree = puzzleFor(TREE);

test('the Hollow Word Tree is a real second blending gate in a new place', () => {
  assert.ok(tree, 'the words woods need a second blending gate');
  assert.equal(tree.kind, 'blend');
  assert.equal(tree.zone, 'words');
  assert.notEqual(tree.zone, arch.zone, 'a second arch in another clearing is a clone');
  assert.equal(tree.mechanism, 'hollow-tree', 'the tree must not reuse the arch presentation');
  assert.equal(tree.word, 'cat');
  assert.deepEqual(tree.sequence, soundsOf('cat'));
  assert.deepEqual(tree.sequence, ['c', 'a', 't']);
  assert.deepEqual(
    tree.sequence.map(phonemeSay),
    ['kuh', 'ah', 'tuh'],
    'the cat sounds are not the sounds of cat',
  );
  assert.equal(tree.answer, 'c');
  const ids = tree.choices.map((c) => c.id);
  for (const id of tree.sequence) assert.ok(ids.includes(id), `no stone for /${id}/`);
  assert.equal(ids.filter((id) => !tree.sequence.includes(id)).length, 1, 'exactly one distractor');
  for (const choice of tree.choices) {
    assert.equal(choice.glyph.kind, 'word', `${choice.id} has no letter`);
    assert.ok(Number.isFinite(choice.at.x) && Number.isFinite(choice.at.z), `${choice.id} has no place`);
  }
  for (const field of ['instruction', 'hint', 'success', 'wrong']) {
    assert.ok(tree[field].length > 40, `${field} is too thin to teach`);
  }
  assert.match(tree.instruction, /cat/);
  assert.match(tree.instruction, /kuh\.\.\. ah\.\.\. tuh/);
  assert.match(successLine(tree), /cat/i);
  assert.match(wrongLine(tree), /kuh/);
});

test('the tree takes only the next sound and never gives progress back', () => {
  for (let progress = 0; progress < tree.sequence.length; progress += 1) {
    const next = blendStep(tree.word, progress);
    for (const choice of tree.choices) {
      const advanced = blendIsNext(tree.word, progress, choice.id) ? progress + 1 : progress;
      assert.ok(advanced >= progress, 'progress went backwards');
      if (choice.id === next) assert.equal(advanced, progress + 1, `/${choice.id}/ did not advance`);
      else assert.equal(advanced, progress, `/${choice.id}/ advanced a step it should not`);
    }
  }
  assert.equal(blendComplete(tree.word, 0), false);
  assert.equal(blendComplete(tree.word, tree.sequence.length), true);
});

test('the tree narrows like a gate, never like a quiz', () => {
  assert.deepEqual(dimmedChoices(tree, 12, 'gentle', 0), ['p']);
  for (let progress = 0; progress <= tree.sequence.length; progress += 1) {
    const dim = dimmedChoices(tree, 12, 'gentle', progress);
    for (const id of tree.sequence.slice(progress)) {
      assert.equal(dim.includes(id), false, `/${id}/ was dimmed while still needed`);
    }
  }
  assert.equal(puzzleSkill(tree), puzzleSkill(arch), 'both stations teach the same skill');
  assert.ok(PUZZLE_KINDS.includes('blend'));
});
