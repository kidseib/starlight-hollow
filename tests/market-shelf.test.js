import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import { SHOP_ITEMS, priceLine, priceWords } from '../src/game/shop.js';
import { shopFocusStep } from '../src/ui/hud.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

test('every jar speaks its real price in words, then says how to buy', () => {
  const lines = SHOP_ITEMS.map((item) => priceLine(item));
  assert.equal(new Set(lines).size, SHOP_ITEMS.length, 'no two jars sound alike');
  for (const [i, item] of SHOP_ITEMS.entries()) {
    const line = lines[i];
    assert.match(line, new RegExp(`^${item.name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}\\. `));
    assert.ok(line.includes(`${priceWords(item.price)} sparkles.`), `${item.id}: ${line}`);
    assert.ok(line.endsWith('Zap it again to buy it.'), `${item.id}: ${line}`);
    assert.ok(!/\d/.test(line), `${item.id} must not read a digit aloud`);
  }
});

test('prices read like a person', () => {
  assert.equal(priceWords(40), 'forty');
  assert.equal(priceWords(70), 'seventy');
  assert.equal(priceWords(90), 'ninety');
  assert.equal(priceWords(110), 'one hundred and ten');
  assert.equal(priceWords(21), 'twenty-one');
  assert.equal(priceWords(100), 'one hundred');
});

test('the shelf aim wraps at both ends for a pad or arrow keys', () => {
  assert.equal(shopFocusStep(4, -1, 1), 0);
  assert.equal(shopFocusStep(4, -1, -1), 3);
  assert.equal(shopFocusStep(4, 3, 1), 0);
  assert.equal(shopFocusStep(4, 0, -1), 3);
  assert.equal(shopFocusStep(0, 0, 1), -1);
});

test('the market is a picture shelf, not a text grid', () => {
  const html = read('index.html');
  const shop = html.slice(html.indexOf('id="shop"'), html.indexOf('id="fader"'));
  assert.ok(shop.includes('class="shop-items"'), 'the shelf exists');
  assert.ok(!shop.includes('shop-name') && !shop.includes('shop-blurb') && !shop.includes('shop-price'),
    'no name, blurb or price text lives in the shop markup');
  assert.ok(!/<h2|shop-badge|All done/.test(shop), 'the shop teaches with pictures and voice, not a heading or text button');
  assert.ok(shop.includes('id="shop-close"') && shop.includes('aria-label="Leave the market"'), 'the exit is a picture button');
  assert.ok(shop.includes('id="shop-line"') && shop.includes('class="sr-only"'), 'captions stay available to a screen reader without drawing');

  const hud = read('src/ui/hud.js');
  const render = hud.slice(hud.indexOf('_renderShop('), hud.indexOf('hideShop()'));
  assert.ok(render.includes('shop-jar') && render.includes("'jar-picture'"), 'each jar is a painted button');
  assert.ok(!/createTextNode|shop-name|shop-blurb|shop-price/.test(render), 'the renderer adds no text card');
  assert.ok(!/\p{Extended_Pictographic}/u.test(render), 'no emoji stands in for art');
});

test('the two-zap path is wired for mouse, keyboard and pad', () => {
  const game = read('src/game/game.js');
  assert.ok(game.includes('zapShopJar(id)'), 'game owns the jar zap');
  assert.ok(game.includes('this.shopTargetId !== id'), 'a different jar starts a new price, not a purchase');
  assert.ok(game.includes('const line = priceLine(item)') && game.includes('this.voice.say(line)'), 'the first zap speaks name, price and next step');
  assert.ok(game.includes('return this.beginShopPayment(item);'), 'the second zap opens the coin bowl, not a silent charge');
  assert.ok(game.includes('this.shopTargetId = null;') && game.includes('this.hud.selectShopJar(null)'), 'a purchase clears the aim');

  const hud = read('src/ui/hud.js');
  for (const method of ['moveShopFocus(', 'zapShopFocus()', 'selectShopJar(', 'zapJar(']) {
    assert.ok(hud.includes(method), `HUD exposes ${method}`);
  }
  const main = read('src/main.js');
  assert.ok(main.includes('function pollShopPad()') && main.includes('hud.zapShopFocus()'),
    'a gamepad can aim and zap the shelf');
  assert.ok(read('src/engine/audio.js').includes('jar()'), 'the jar has its own glassy SFX');
});
