import io

p = 'scripts/smoke.mjs'
s = io.open(p, encoding='utf-8').read()

old = "await page.waitForTimeout(Math.min(settleMs, 2000));"
new = '''// The first seconds are an establishing view with the intro narration over it;
// the scene a child plays is the one after that. Wait for the intro bubble to
// go and the voice to fall idle (bounded), so every runner judges the same
// phase of play instead of whichever view the camera happened to hold when
// Play was pressed. Without this the gate samples the wide establishing view
// (~980 draw calls) on a slow runner and normal play (~880) on a fast one.
await page.waitForFunction(() => {
  const bubble = document.querySelector('#bubble');
  const idle = !(window.__starlight?.voice?.busy ?? false);
  return idle && (!bubble || bubble.classList.contains('hidden'));
}, null, { timeout: 45000 }).catch(() => {});
await page.waitForTimeout(Math.min(settleMs, 2000));'''
assert s.count(old) == 1
s = s.replace(old, new, 1)

old2 = '''    if (n >= 60) resolve({ calls, tris });'''
new2 = '''    if (n >= 150) resolve({ calls, tris });'''
assert s.count(old2) == 1
s = s.replace(old2, new2, 1)

old3 = "// Sample a second of frames and\n"
new3 = "// Judge the median of three seconds of frames, after the intro has ended.\n"
if s.count(old3) == 1:
    s = s.replace(old3, new3, 1)

io.open(p, 'w', encoding='utf-8').write(s)
print('smoke waits for the intro and measures 150 frames')
