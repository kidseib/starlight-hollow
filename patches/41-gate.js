  // The Twin Spouts: the falls' skip-counting station. The Counting Steps
  // raise flat stones; these are five spouts on a cliff, opened two numbers at
  // a time, and the reward is water running down into a lantern-lit pool.
  {
    id: 'falls-spouts',
    zone: 'falls',
    kind: 'skip',
    mechanism: 'spout-ladder',
    subject: 'numbers',
    title: 'The Twin Spouts',
    at: { x: 26, z: -8 },
    faceTo: { x: 0, z: 0 },
    icon: '💧',
    instruction:
      'Five spouts are sleeping in the falls, and each one wakes on a number you count by twos. Count with me: two, four, six, eight, ten! Zap the number stones in that order and every spout will pour.',
    hint: 'Count by twos with me: two, four, six, eight, ten. Zap two first, then four, then six.',
    success: 'Two, four, six, eight, ten! Every spout is pouring, the water is running down the flume, and the little lantern boat is sailing into the pool. Watch it go!',
    wrong: 'That number is not next. Count by twos: two... four... six... Try two first.',
    sequence: skipOrder(2, 5),
    choices: [
      { id: '2', glyph: numberGlyph('2'), at: { x: 22, z: -4 } },
      { id: '4', glyph: numberGlyph('4'), at: { x: 25, z: -2.5 } },
      { id: '6', glyph: numberGlyph('6'), at: { x: 28, z: -3.5 } },
      { id: '8', glyph: numberGlyph('8'), at: { x: 31, z: -5.5 } },
      { id: '10', glyph: numberGlyph('10'), at: { x: 33.5, z: -8.5 } },
      { id: skipDistractor(skipOrder(2, 5)), glyph: numberGlyph(skipDistractor(skipOrder(2, 5))), at: { x: 24, z: -9.5 } },
    ],
    answer: '2',
  },
