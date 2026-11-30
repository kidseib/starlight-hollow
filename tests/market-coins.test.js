import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';

import {
  SHOP_ITEMS,
  COIN_VALUES,
  coinBreakdown,
  coinChoices,
  payCoinStates,
  payStatus,
  payLine,
  coinValueLine,
  changeLine,
  priceWords,
} from '../src/game/shop.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');

/** The tray logic: add the child's coins until the bowl reaches the price. */
function countCoins({ price, purse, coins }) {
  let paid = 0;
  for (const coin of coins) {
    if (paid + coin > purse) break;
    paid += coin;
    if (paid >= price) break;
  }
  return payStatus({ price, paid, purse });
}

test('coin pictures always add up and use only the three taught values', () => {
  for (const amount of [0, 10, 20, 30, 40, 70, 90, 110, 150, 200]) {
    const coins = coinBreakdown(amount);
    assert.equal(coins.reduce((sum, value) => sum + value, 0), amount, `${amount} must add up`);
    assert.ok(coins.every((value) => COIN_VALUES.includes(value)), `${amount} uses a real coin`);
    assert.deepEqual(coins, [...coins].sort((a, b) => b - a), 'the biggest picture is laid first');
  }
  assert.deepEqual(coinBreakdown(40), [20, 20]);
  assert.deepEqual(coinBreakdown(70), [50, 20]);
  assert.deepEqual(coinBreakdown(110), [50, 50, 10]);
  assert.deepEqual(coinBreakdown(-5), []);
});

test('the tray never offers a coin the purse cannot cover', () => {
  assert.deepEqual(coinChoices(50, 0), [10, 20, 50]);
  assert.deepEqual(coinChoices(40, 0), [10, 20], 'a forty-sparkle purse cannot produce a fifty coin');
  assert.deepEqual(coinChoices(40, 30), [10]);
  assert.deepEqual(coinChoices(40, 40), []);

  const exact = payStatus({ price: 40, paid: 40, purse: 50 });
  assert.equal(exact.enough, true);
  assert.equal(exact.change, 0);
  assert.equal(exact.remaining, 10);

  const over = payStatus({ price: 40, paid: 50, purse: 50 });
  assert.equal(over.enough, true);
  assert.equal(over.change, 10);
  assert.equal(over.remaining, 0);
});

test('a reopened bowl arms its coins again after a settled purchase', () => {
  // The browser exposed this: after one exact purchase every coin was left
  // disabled, so opening a second jar offered a bowl no child could fill.
  assert.deepEqual(payCoinStates({ purse: 127, paid: 0 }), [
    { value: 10, disabled: false },
    { value: 20, disabled: false },
    { value: 50, disabled: false },
  ]);
  assert.deepEqual(payCoinStates({ purse: 27, paid: 0 }), [
    { value: 10, disabled: false },
    { value: 20, disabled: false },
    { value: 50, disabled: true },
  ]);
  assert.ok(payCoinStates({ purse: 127, paid: 100, done: true }).every((coin) => coin.disabled));

  const hud = read('src/ui/hud.js');
  const open = hud.slice(hud.indexOf('showShopPayment('), hud.indexOf('updateShopPayment('));
  assert.ok(open.includes('payCoinStates({ purse, paid })'), 'opening must re-arm from the purse');
  assert.ok(hud.includes('payCoinStates({ purse, paid, done })'), 'settling must disable the coins');
});

test('every counted line is spoken words, never digits or stale instructions', () => {
  const payLines = SHOP_ITEMS.map((item) => payLine(item));
  assert.equal(new Set(payLines).size, SHOP_ITEMS.length, 'each gift opens with its own line');
  for (const [i, item] of SHOP_ITEMS.entries()) {
    const line = payLines[i];
    assert.ok(line.includes(`costs ${priceWords(item.price)} sparkles.`), line);
    assert.ok(line.endsWith('Tap coins into the bowl.'), line);
    assert.ok(!/\d/.test(line), 'no digit is ever read aloud');
    assert.ok(!line.includes('Zap it again'), 'the old second-zap instruction is replaced');
  }

  assert.equal(coinValueLine(10), 'Ten sparkles.');
  assert.equal(coinValueLine(20), 'Twenty sparkles.');
  assert.equal(coinValueLine(50), 'Fifty sparkles.');

  assert.equal(changeLine(0), 'That is exactly right!');
  assert.equal(changeLine(10), 'That is enough! Here is your change: ten sparkles.');
  assert.equal(changeLine(20), 'That is enough! Here is your change: twenty sparkles.');
  assert.equal(changeLine(30), 'That is enough! Here is your change: thirty sparkles.');
  assert.equal(changeLine(40), 'That is enough! Here is your change: forty sparkles.');
  for (const amount of [0, 10, 20, 30, 40]) assert.ok(!/\d/.test(changeLine(amount)));
});

test('the coin bowl is wired to the same aim-and-press path as the shelf', () => {
  const game = read('src/game/game.js');
  for (const marker of [
    'beginShopPayment(item)',
    'payShopCoin(value)',
    '_finishShopPayment(change, token)',
    'cancelShopPayment()',
    'this.audio.coin?.(coin)',
    'this.audio.coins?.(change)',
    'this.shopCoins.push(coin)',
    'coins: [...this.shopCoins]',
    'this.buyItem(item.id, { announce: false })',
    'onEnd: () => this._finishShopPayment(status.change, token)',
    'purse: this.sparkleCount',
    'this.hud.setShopLine(line)',
    'this.hud.setShopLine(priceLine(item))',
    'this.shopToken',
  ]) {
    assert.ok(game.includes(marker), `game wiring missing: ${marker}`);
  }

  const hud = read('src/ui/hud.js');
  for (const marker of [
    'showShopPayment(',
    'updateShopPayment(',
    'showShopChange(',
    'endShopPayment()',
    'onCoin?.(Number(coin.dataset.value))',
    "this.shopMode === 'pay'",
    "querySelectorAll('.shop-coin:not(:disabled)')",
    'payCoinStates({ purse, paid, done })',
    "coin.classList.add('aimed')",
    'coin.focus({ preventScroll: true })',
    'purse = null',
    'this._payState?.item?.id',
    'this.shelfHandlers = handlers',
    'this.shopHandlers = this.shelfHandlers',
    'jar.focus({ preventScroll: true })',
    '_renderPayBowl(paidOrCoins)',
    'Array.isArray(paidOrCoins)',
  ]) {
    assert.ok(hud.includes(marker), `HUD wiring missing: ${marker}`);
  }

  const main = read('src/main.js');
  assert.ok(main.includes('function pollShopPad()') && main.includes('hud.zapShopFocus()'), 'pad A/RT uses the same aim');

  const html = read('index.html');
  for (const id of ['shop-pay', 'pay-target', 'pay-bowl', 'pay-change', 'pay-coins', 'pay-total', 'pay-back']) {
    assert.ok(html.includes(`id="${id}"`), `payment markup missing #${id}`);
  }
  const css = read('src/style.css');
  assert.ok(css.includes('.shop-items.hidden') && css.includes('.shop-pay.hidden'), 'the two trays cannot both draw');
  assert.ok(css.includes('.shop-coin.aimed') && css.includes('.pay-coin-face.landed'), 'aim and landing are visible');
  assert.ok(read('src/engine/audio.js').includes('coin(value = 10)'), 'coins have their own SFX');
});

test('counting settles on the real price and returns the difference as change', () => {
  const cases = [
    { price: 40, purse: 50, coins: [20, 20], paid: 40, change: 0 },
    { price: 40, purse: 50, coins: [50], paid: 50, change: 10 },
    { price: 70, purse: 80, coins: [50, 20], paid: 70, change: 0 },
    { price: 70, purse: 120, coins: [50, 50], paid: 100, change: 30 },
    { price: 90, purse: 100, coins: [50, 20, 20], paid: 90, change: 0 },
    { price: 110, purse: 150, coins: [50, 50, 50], paid: 150, change: 40 },
  ];
  for (const c of cases) {
    const status = countCoins(c);
    assert.equal(status.enough, true, `${c.price} must be reachable`);
    assert.equal(status.paid, c.paid, `${c.price}: paid ${status.paid}`);
    assert.equal(status.change, c.change, `${c.price}: change ${status.change}`);
    assert.equal(status.change % 10, 0, 'change is whole ten-sparkle coins');
    assert.ok(status.change <= 40, 'the first reaching coin cannot strand more than forty');
    // The existing economy charges the price, never the coins laid out. The
    // difference is therefore already kept in the purse; the tray is a picture
    // of the same transaction, not a second wallet.
    assert.equal(c.purse - c.price, c.purse - c.paid + c.change);
  }

  const short = countCoins({ price: 90, purse: 40, coins: [20, 20] });
  assert.equal(short.enough, false);
  assert.equal(short.change, 0);
  assert.deepEqual(short.choices, []);
});

test('the compiler bakes every new coin and change line', () => {
  const script = read('scripts/voice-script.mjs');
  assert.ok(script.includes("add('market-pay', payLine(item)"), 'instruction lines are compiled');
  assert.ok(script.includes("for (const value of COIN_VALUES) add('coin-value'"), 'coin values are compiled');
  assert.ok(script.includes("for (const change of [0, 10, 20, 30, 40]) add('coin-change'"), 'all five change states are compiled');
  assert.equal(SHOP_ITEMS.length + COIN_VALUES.length + 5, 12, 'four jars, three coins, five change states');
});
