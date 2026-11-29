import io


def edit(path, pairs):
    s = io.open(path, encoding='utf-8').read()
    for old, new in pairs:
        assert old in s, f'{path}: missing {old[:70]!r}'
        s = s.replace(old, new, 1)
    io.open(path, 'w', encoding='utf-8').write(s)


edit('index.html', [
    ('<div class="chip" id="chip-stars" title="Starberries">',
     '<div class="chip hidden" id="chip-stars" title="Starberries">'),
    ('<span class="disc-ico" aria-hidden="true"><i></i></span><span id="discovery-count">0/13</span>',
     '<span class="disc-ico" aria-hidden="true"><i></i></span>'
     '<span class="disc-pips" id="disc-pips" role="img" aria-label="Treasures found"></span>'),
    ('<span class="chip-icon" id="tool-icon">🔮</span>',
     '<img class="chip-icon" id="tool-icon" alt="" width="22" height="22">'),
    ('<div class="chip chip-zone" id="chip-zone">Sunbeam Meadow</div>',
     '<div class="chip chip-zone hidden" id="chip-zone">Sunbeam Meadow</div>'),
    ('<div class="chip chip-controls" id="chip-controls" data-device="mouse" aria-label="Controls">',
     '<div class="chip chip-controls hidden" id="chip-controls" data-device="mouse" aria-label="Controls">'),
    ('<span class="ico">🔮</span><span id="goal-text">Follow Pip</span>',
     '<img class="ico" id="goal-icon" alt="" width="20" height="20"><span id="goal-text">Follow Pip</span>'),
])

edit('src/ui/hud.js', [
    ("import { legendFor } from '../game/controls.js';",
     "import { legendFor } from '../game/controls.js';\nimport { shapeDataUrl } from '../world/ornaments.js';\n\n"
     "/** Four chips is the whole persistent HUD: goal, sparkles, treasures, tool. */\n"
     "export const HUD_CHIP_BUDGET = 4;\n"
     "export const PERSISTENT_CHIPS = ['chip-goal', 'chip-sparkles', 'chip-discoveries', 'chip-tool'];\n\n"
     "/** One bud per hidden treasure; found buds are lit and grow. */\n"
     "export function pipSlots(found, total) {\n"
     "  const slots = Math.max(0, Math.floor(Number(total) || 0));\n"
     "  const lit = Math.max(0, Math.min(slots, Math.floor(Number(found) || 0)));\n"
     "  return Array.from({ length: slots }, (_, i) => i < lit);\n"
     "}"),
    ("    this.device = 'mouse';",
     "    this.device = 'mouse';\n"
     "    this.discoveryPips = document.getElementById('disc-pips');\n"
     "    this.goalIcon = document.getElementById('goal-icon');\n"
     "    if (this.goalIcon) this.goalIcon.src = shapeDataUrl('star', { size: 64 });\n"
     "    this._discLit = -1;"),
    ("  setDiscoveries(count, total) {\n"
     "    this.discoveryCount ||= document.getElementById('discovery-count');\n"
     "    this.discoveryChip ||= document.getElementById('chip-discoveries');\n"
     "    if (!this.discoveryCount) return;\n"
     "    const text = `${count}/${total}`;\n"
     "    if (this.discoveryCount.textContent === text) return;\n"
     "    this.discoveryCount.textContent = text;\n"
     "    this.discoveryChip.classList.toggle('is-full', total > 0 && count >= total);\n"
     "    this.discoveryChip.classList.remove('pulse');\n"
     "    void this.discoveryChip.offsetWidth;\n"
     "    this.discoveryChip.classList.add('pulse');\n"
     "  }",
     "  setDiscoveries(count, total) {\n"
     "    this.discoveryChip ||= document.getElementById('chip-discoveries');\n"
     "    this.discoveryPips ||= document.getElementById('disc-pips');\n"
     "    if (!this.discoveryPips) return;\n"
     "    const states = pipSlots(count, total);\n"
     "    if (this.discoveryPips.children.length !== states.length) {\n"
     "      this.discoveryPips.textContent = '';\n"
     "      for (let i = 0; i < states.length; i += 1) {\n"
     "        const bud = document.createElement('i');\n"
     "        bud.className = 'pip';\n"
     "        this.discoveryPips.appendChild(bud);\n"
     "      }\n"
     "    }\n"
     "    Array.from(this.discoveryPips.children).forEach((bud, i) => {\n"
     "      bud.classList.toggle('lit', states[i]);\n"
     "      bud.classList.toggle('fresh', states[i] && this._discLit >= 0 && i === count - 1);\n"
     "    });\n"
     "    this.discoveryPips.setAttribute('aria-label', `${count} of ${total} treasures found`);\n"
     "    if (this._discLit === count) return;\n"
     "    this._discLit = count;\n"
     "    this.discoveryChip?.classList.toggle('is-full', total > 0 && count >= total);\n"
     "    this.discoveryChip?.classList.remove('pulse');\n"
     "    void this.discoveryChip?.offsetWidth;\n"
     "    this.discoveryChip?.classList.add('pulse');\n"
     "  }"),
    ("  setTool(tool) {\n"
     "    const info = tool === 'whisk' ? { icon: '🌀', name: 'Leafwhisk' } : { icon: '🔮', name: 'Starbolt' };\n"
     "    if (this.toolIcon) this.toolIcon.textContent = info.icon;",
     "  setTool(tool) {\n"
     "    const info = tool === 'whisk'\n"
     "      ? { shape: 'flower', name: 'Leafwhisk' }\n"
     "      : { shape: 'star', name: 'Starbolt' };\n"
     "    if (this.toolIcon) this.toolIcon.src = shapeDataUrl(info.shape, { size: 64 });"),
    ("      if (item.image) {\n"
     "        const img = document.createElement('img');\n"
     "        img.src = item.image;\n"
     "        img.alt = '';\n"
     "        img.style.width = '52px';\n"
     "        img.style.height = '52px';\n"
     "        img.style.display = 'block';\n"
     "        ico.appendChild(img);\n"
     "      } else {\n"
     "        ico.textContent = item.owned ? '\\u2b50' : item.icon;\n"
     "      }",
     "      const img = document.createElement('img');\n"
     "      img.src = item.image ?? shapeDataUrl(item.shape ?? 'star', { size: 96, plate: true });\n"
     "      img.alt = '';\n"
     "      img.style.width = '52px';\n"
     "      img.style.height = '52px';\n"
     "      img.style.display = 'block';\n"
     "      ico.appendChild(img);"),
    ("      const price = document.createElement('span');\n"
     "      price.className = 'shop-price';\n"
     "      price.textContent = item.owned ? '⭐' : `✨ ${item.price}`;\n",
     "      const price = document.createElement('span');\n"
     "      price.className = 'shop-price';\n"
     "      const spark = document.createElement('img');\n"
     "      spark.src = shapeDataUrl('star', { size: 48 });\n"
     "      spark.alt = '';\n"
     "      spark.width = 18;\n"
     "      spark.height = 18;\n"
     "      spark.style.display = 'inline-block';\n"
     "      spark.style.verticalAlign = '-3px';\n"
     "      price.append(spark, document.createTextNode(item.owned ? ' Yours!' : ` ${item.price}`));\n"),
])
print('hud reduced to four chips with growing pips')
