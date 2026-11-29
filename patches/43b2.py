import io


def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert old in s, f'{path}: missing {old[:70]!r}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)


# ---------- B-08: pips grow, and the grown-up chips stay out of play ----------
s = io.open('src/style.css', encoding='utf-8').read()
assert '#chip-discoveries .disc-ico {' in s
pips = """#chip-discoveries .disc-pips {
  display: inline-flex;
  align-items: flex-end;
  gap: 3px;
}

#chip-discoveries .disc-pips .pip {
  width: 7px;
  height: 7px;
  border-radius: 50%;
  background: rgba(120, 104, 74, 0.28);
  box-shadow: inset 0 0 0 1.5px rgba(58, 49, 72, 0.28);
  transition: transform 0.25s ease, background 0.25s ease;
}

#chip-discoveries .disc-pips .pip.lit {
  background: linear-gradient(160deg, #ffe9a8, #ffb52e 70%);
  transform: scale(1.45);
}

#chip-discoveries .disc-pips .pip.fresh {
  animation: pipGrow 0.5s ease;
}

@keyframes pipGrow {
  0% { transform: scale(1); }
  55% { transform: scale(2.1); }
  100% { transform: scale(1.45); }
}

"""
s = s.replace('#chip-discoveries .disc-ico {', pips + '#chip-discoveries .disc-ico {', 1)
io.open('src/style.css', 'w', encoding='utf-8').write(s)

# ---------- B-09: the market's star sprite is painted, not emoji ----------
edit('src/game/shop.js', [("{ kind: 'icon', text: '⭐' }", "{ kind: 'shape', shape: 'star' }")])

# ---------- shop test: pictures are painted shapes, never emoji ----------
edit('tests/shop.test.js', [
    ("    assert.ok(item.icon && item.name && item.line && item.blurb, `${item.id} needs pictures and a spoken line`);",
     "    assert.ok(item.shape && item.name && item.line && item.blurb, `${item.id} needs a painted picture and a spoken line`);\n"
     "    assert.equal(item.icon, undefined, `${item.id} must not carry an emoji icon`);"),
    ("  assert.equal(status[0].icon, '🧲');", "  assert.equal(status[0].shape, 'magnet');"),
])
print('pips styled, market cards painted')
