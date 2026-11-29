  // The Crate Ferry: group counting in fives. The spouts count by twos on a
  // cliff; the ferry loads a stack of five crates per group and edges further
  // across the water until fifteen lights the far bank.
  {
    id: 'falls-fives',
    zone: 'falls',
    kind: 'groups',
    mechanism: 'crate-ferry',
    subject: 'numbers',
    title: 'The Crate Ferry',
    at: { x: -26, z: -4 },
    faceTo: { x: 0, z: 0 },
    icon: '⛴️',
    instruction:
      'The ferry carries crates in groups of five. Count with me: five, ten, fifteen! Zap the number stones in that order and each group of five will load onto the raft.',
    hint: 'Count in fives with me: five, ten, fifteen. Zap five first, then ten, then fifteen.',
    success: 'Five, ten, fifteen! Three groups of five is fifteen crates, all the way across. The far bank lanterns are lit!',
    wrong: 'That is not the next group. Count in fives: five... ten... fifteen. Try five first.',
    sequence: groupOrder(3, 5),
    choices: [
      { id: '5', glyph: numberGlyph('5'), at: { x: -21, z: -1 } },
      { id: '10', glyph: numberGlyph('10'), at: { x: -24, z: 1.5 } },
      { id: '15', glyph: numberGlyph('15'), at: { x: -27, z: 0 } },
      { id: groupDistractor(groupOrder(3, 5)), glyph: numberGlyph(groupDistractor(groupOrder(3, 5))), at: { x: -22, z: -4.5 } },
    ],
    answer: '5',
  },
