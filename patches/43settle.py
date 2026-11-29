import io

p = 'scripts/smoke.mjs'
s = io.open(p, encoding='utf-8').read()

old = "const settleMs = Number(process.env.SMOKE_SETTLE_MS || 6000);"
new = ("const settleMs = Number(process.env.SMOKE_SETTLE_MS || 6000);\n"
       "// The scene is not settled until the establishing view gives way to play;\n"
       "// that view costs ~980 calls, play ~60-880. Waiting for the count to fall\n"
       "// under this ceiling is what makes the gate deterministic, instead of\n"
       "// measuring whichever pose the camera happened to hold when Play was pressed.\n"
       "const settleCeiling = Number(process.env.SMOKE_SETTLE_CEILING || 600);")
assert s.count(old) == 1
s = s.replace(old, new, 1)

old2 = "while (Date.now() - settleStart < 20000) {"
new2 = "while (Date.now() - settleStart < 25000) {"
assert s.count(old2) == 1
s = s.replace(old2, new2, 1)

old3 = "  if (calls > 0 && Math.abs(calls - lastCalls) <= 2) steady += 1;"
new3 = "  if (calls > 0 && calls <= settleCeiling && Math.abs(calls - lastCalls) <= 2) steady += 1;"
assert s.count(old3) == 1
s = s.replace(old3, new3, 1)

io.open(p, 'w', encoding='utf-8').write(s)
print('smoke waits for the establishing view to give way')
