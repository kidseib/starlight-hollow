import io

p = 'scripts/smoke.mjs'
s = io.open(p, encoding='utf-8').read()

start = s.index('// Report-only: measure the establishing view')
end = s.index('const introPeak = introSorted[introSorted.length - 1] ?? 0;') + len('const introPeak = introSorted[introSorted.length - 1] ?? 0;\n\n')
block = s[start:end]
s = s[:start] + s[end:]

anchor = "await page.waitForTimeout(600);\n\nawait page.click('#play-btn');"
assert s.count(anchor) == 1
replacement = "await page.waitForTimeout(600);\n\n" + block.replace('before the\n// camera settles onto the player', 'on the title screen, before Play') + "await page.click('#play-btn');"
assert s.count(anchor) == 1
s = s.replace(anchor, replacement, 1)
io.open(p, 'w', encoding='utf-8').write(s)
print('establishing view now measured on the title screen')
