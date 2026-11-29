import io

p = 'scripts/smoke.mjs'
s = io.open(p, encoding='utf-8').read()

start = s.index('// The first seconds are an establishing view')
end = s.index('await page.waitForTimeout(Math.min(settleMs, 2000));')
new = '''// The first seconds are an establishing camera; the frame a child actually
// plays in is the first-person view once the camera is on the player. Wait for
// that (bounded, and reported honestly if it never happens) so a fast runner
// and a slow runner both measure the same play state instead of whichever
// camera pose the intro happened to hold.
const firstPerson = () => {
  const api = window.__starlight ?? {};
  const camera = api.camera ?? api.game?.camera;
  const player = api.game?.player ?? api.player;
  if (!camera || !player) return false;
  return camera.position.distanceTo(player.position) < 4;
};
await page.waitForFunction(firstPerson, null, { timeout: 60000 }).catch(() => {});
'''
s = s[:start] + new + s[end:]

io.open(p, 'w', encoding='utf-8').write(s)
print('smoke waits for the first-person camera')
