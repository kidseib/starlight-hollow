// The HUD is intentionally sparse: big numbers, big pictures, and one sentence
// at a time. Text always mirrors the spoken line so grown-ups can follow too.

import { legendFor } from '../game/controls.js';
import { COIN_VALUES, coinBreakdown, coinChoices, payCoinStates, priceWords } from '../game/shop.js';
import { shapeDataUrl } from '../world/ornaments.js';

/** Four chips is the whole persistent HUD: goal, sparkles, treasures, tool. */
export const HUD_CHIP_BUDGET = 4;
export const PERSISTENT_CHIPS = ['chip-goal', 'chip-sparkles', 'chip-discoveries', 'chip-tool'];

/**
 * There are four chips on screen and never a fifth. The basket is the one
 * contextual slot: while a child carries bundles it takes the tool chip's
 * place, because what is in the basket matters more than what is in hand.
 */
export function chipPlan(basket = 0) {
  const carrying = Math.max(0, Math.floor(Number(basket) || 0)) > 0;
  return carrying
    ? ['chip-goal', 'chip-sparkles', 'chip-discoveries', 'chip-bundles']
    : [...PERSISTENT_CHIPS];
}

/** One bud per hidden treasure; found buds are lit and grow. */
export function pipSlots(found, total) {
  const slots = Math.max(0, Math.floor(Number(total) || 0));
  const lit = Math.max(0, Math.min(slots, Math.floor(Number(found) || 0)));
  return Array.from({ length: slots }, (_, i) => i < lit);
}

/**
 * The market's aim: left and right wrap around the shelf, so a controller child
 * can never get stuck on an end jar. `current` may be -1 for "nothing aimed".
 */
export function shopFocusStep(length, current, step) {
  const count = Math.max(0, Math.floor(Number(length) || 0));
  if (!count) return -1;
  if (current < 0 || current >= count) return step < 0 ? count - 1 : 0;
  return ((current + (step < 0 ? -1 : 1)) % count + count) % count;
}

/** The goal chip's growing row: what is done, out of how many, of what kind. */
export function goalProgress(kind, done, total) {
  const count = Math.max(0, Math.floor(Number(total) || 0));
  const lit = Math.max(0, Math.min(count, Math.floor(Number(done) || 0)));
  return { kind: kind || '', lit, total: count };
}

export class HUD {
  constructor({ voice, audio } = {}) {
    this.voice = voice;
    this.audio = audio;
    this.bubble = document.getElementById('bubble');
    this.bubbleText = document.getElementById('bubble-text');
    this.bubbleFace = document.getElementById('bubble-face');
    this.repeatBtn = document.getElementById('repeat-btn');
    this.bubbleOwner = null;
    this.feedback = document.getElementById('feedback');
    this.hint = document.getElementById('hint');
    this.bannerEl = document.getElementById('banner');
    this.bannerTitle = document.getElementById('banner-title');
    this.bannerSub = document.getElementById('banner-sub');
    this.sparkleCount = document.getElementById('sparkle-count');
    this.sparkleChip = document.getElementById('chip-sparkles');
    this.sparkleIcon = document.getElementById('sparkle-icon');
    if (this.sparkleIcon) this.sparkleIcon.src = shapeDataUrl('star', { size: 64 });
    this.starSlots = document.querySelectorAll('#star-slots i');
    this.zoneChip = document.getElementById('chip-zone');
    this.goalText = document.getElementById('goal-text');
    this.crosshair = document.getElementById('crosshair');
    this.toastStack = document.getElementById('toast-stack');
    this.upgradeRow = document.getElementById('upgrade-row');
    this.shardRow = null;
    this.badgeRow = null;
    this.shop = document.getElementById('shop');
    this.shopItems = document.getElementById('shop-items');
    this.shopPurse = document.getElementById('shop-purse');
    this.shopLine = document.getElementById('shop-line');
    this.shopClose = document.getElementById('shop-close');
    this.shopPay = document.getElementById('shop-pay');
    this.payTarget = document.getElementById('pay-target');
    this.payBowl = document.getElementById('pay-bowl');
    this.payChange = document.getElementById('pay-change');
    this.payCoins = document.getElementById('pay-coins');
    this.payTotal = document.getElementById('pay-total');
    this.payFill = document.getElementById('pay-fill');
    this.payPicture = document.getElementById('pay-picture');
    this.payBack = document.getElementById('pay-back');
    this.payDemo = document.getElementById('pay-demo');
    this.shopMode = 'shelf';
    this._payState = null;
    this.shopHandlers = {};
    this.shelfHandlers = {};
    this.shopClose?.addEventListener('click', () => this.shopHandlers.onClose?.());
    this.shopItems?.addEventListener('click', (e) => {
      const jar = e.target.closest('.shop-jar');
      if (jar) this.shopHandlers.onZap?.(jar.dataset.id);
    });
    this.payCoins?.addEventListener('click', (e) => {
      const coin = e.target.closest('.shop-coin');
      if (!coin || coin.disabled) return;
      // Mouse and touch have no separate aim step: the coin just pressed is the
      // coin the child means, so move the visible ring there before counting it.
      this.payCoins.querySelectorAll('.shop-coin').forEach((el) => el.classList.remove('aimed'));
      coin.classList.add('aimed');
      coin.focus({ preventScroll: true });
      this.shopHandlers.onCoin?.(Number(coin.dataset.value));
    });
    this.payBack?.addEventListener('click', () => this.shopHandlers.onBack?.());
    // The shelf is a dialog, not a form: keep arrow/Enter working even after a
    // purchase rerender drops focus to the page body.
    document.addEventListener('keydown', (e) => {
      if (!this.shop || this.shop.classList.contains('hidden')) return;
      if (e.code === 'ArrowLeft' || e.code === 'ArrowRight') {
        e.preventDefault();
        this.moveShopFocus(e.code === 'ArrowRight' ? 1 : -1);
        return;
      }
      if (e.code !== 'Enter' && e.code !== 'NumpadEnter' && e.code !== 'Space') return;
      if (e.repeat || e.target?.closest?.('button')) return;
      // A focused button activates natively; this covers focus lost to the page.
      e.preventDefault();
      this.zapShopFocus();
    });
    this.controlsChip = document.getElementById('chip-controls');
    this.controlsText = document.getElementById('controls-text');
    this.repeatKey = document.getElementById('repeat-key');
    this.toolChip = document.getElementById('chip-tool');
    this.toolIcon = document.getElementById('tool-icon');
    this.toolName = document.getElementById('tool-name');
    this.device = 'mouse';
    this.discoveryPips = document.getElementById('disc-pips');
    this.goalPips = document.getElementById('goal-pips');
    this.goalIcon = document.getElementById('goal-icon');
    if (this.goalIcon) this.goalIcon.src = shapeDataUrl('star', { size: 64 });
    this._discLit = -1;
    this.fader = document.getElementById('fader');
    this.ui = document.getElementById('ui');

    this._bubbleTimer = null;
    this._feedbackTimer = null;
    this._bannerTimer = null;
    this._hintTimer = null;
  }

  replayBubble() {
    // Game handles sign replay; only ordinary dialogue can fall back to the bubble.
    if (this.bubbleOwner || !this.bubble || this.bubble.classList.contains('hidden')) return false;
    const text = this.bubbleText.textContent;
    this.showBubble(text, this.bubbleFace.textContent);
    this.voice?.say(text);
    return true;
  }

  setVisible(on) {
    this.ui.classList.toggle('hidden', !on);
  }

  showBubble(text, face = '✨', owner = null) {
    if (!this.bubble) return;
    this.bubbleText.textContent = text;
    this.bubbleFace.textContent = face;
    this.bubbleOwner = owner;
    this.bubble.classList.remove('hidden');
    this.bubble.inert = false;
    clearTimeout(this._bubbleTimer);
    this._bubbleTimer = setTimeout(() => this.hideBubble(), 14000);
  }

  hideBubble(owner) {
    if (owner !== undefined && owner !== this.bubbleOwner) return;
    this.bubbleOwner = null;
    if (this.bubble) {
      this.bubble.classList.add('hidden');
      this.bubble.inert = true;
    }
    clearTimeout(this._bubbleTimer);
  }

  showFeedback(text, kind = 'good') {
    if (!this.feedback) return;
    this.feedback.textContent = text;
    this.feedback.className = kind;
    clearTimeout(this._feedbackTimer);
    this._feedbackTimer = setTimeout(() => {
      this.feedback.classList.add('hidden');
    }, 1600);
  }

  showHint(text, duration = 4200) {
    if (!this.hint) return;
    this.hint.textContent = text;
    this.hint.classList.remove('hidden');
    clearTimeout(this._hintTimer);
    this._hintTimer = setTimeout(() => this.hint.classList.add('hidden'), duration);
  }

  hideHint() {
    this.hint?.classList.add('hidden');
    clearTimeout(this._hintTimer);
  }

  showBanner(title, sub = '', duration = 3600) {
    if (!this.bannerEl) return;
    this.bannerTitle.textContent = title;
    this.bannerSub.textContent = sub;
    this.bannerEl.classList.remove('hidden');
    clearTimeout(this._bannerTimer);
    this._bannerTimer = setTimeout(() => this.bannerEl.classList.add('hidden'), duration);
  }

  hideBanner() {
    this.bannerEl?.classList.add('hidden');
    clearTimeout(this._bannerTimer);
  }

  setZone(name) {
    if (this.zoneChip) this.zoneChip.textContent = name;
  }

  setGoal(text) {
    if (this.goalText) this.goalText.textContent = text;
  }

  /**
   * Draw the goal's progress as objects that light and grow. A child counts
   * them by shape, not by reading a fraction. An empty kind hides the row.
   */
  setGoalProgress(kind, done, total) {
    this.goalPips ||= document.getElementById('goal-pips');
    const row = this.goalPips;
    if (!row) return;
    const { kind: k, lit, total: n } = goalProgress(kind, done, total);
    if (!k || n === 0) {
      row.classList.add('hidden');
      row.textContent = '';
      row.removeAttribute('data-kind');
      row.removeAttribute('aria-label');
      return;
    }
    row.dataset.kind = k;
    row.classList.remove('hidden');
    if (row.children.length !== n) {
      row.textContent = '';
      for (let i = 0; i < n; i += 1) {
        const pip = document.createElement('i');
        pip.className = 'goal-pip';
        row.appendChild(pip);
      }
    }
    Array.from(row.children).forEach((pip, i) => {
      pip.classList.toggle('lit', i < lit);
    });
    const noun = k === 'berry' ? 'Starberries' : k === 'sign' ? 'signs' : 'ornaments';
    row.setAttribute('aria-label', `${lit} of ${n} ${noun}`);
  }

  setSparkles(n) {
    if (!this.sparkleCount) return;
    if (this.sparkleCount.textContent !== String(n)) {
      this.sparkleCount.textContent = n;
      this.sparkleChip?.classList.remove('pulse');
      void this.sparkleChip?.offsetWidth;
      this.sparkleChip?.classList.add('pulse');
    }
  }

  /** Bounce the sparkle chip, used when a pickup lands so it reads instantly. */
  pulseSparkles() {
    this.sparkleChip ||= document.getElementById('chip-sparkles');
    if (!this.sparkleChip) return;
    this.sparkleChip.classList.remove('pulse');
    void this.sparkleChip.offsetWidth;
    this.sparkleChip.classList.add('pulse');
  }

  setDiscoveries(count, total) {
    this.discoveryChip ||= document.getElementById('chip-discoveries');
    this.discoveryPips ||= document.getElementById('disc-pips');
    if (!this.discoveryPips) return;
    const states = pipSlots(count, total);
    if (this.discoveryPips.children.length !== states.length) {
      this.discoveryPips.textContent = '';
      for (let i = 0; i < states.length; i += 1) {
        const bud = document.createElement('i');
        bud.className = 'pip';
        this.discoveryPips.appendChild(bud);
      }
    }
    Array.from(this.discoveryPips.children).forEach((bud, i) => {
      bud.classList.toggle('lit', states[i]);
      bud.classList.toggle('fresh', states[i] && this._discLit >= 0 && i === count - 1);
    });
    this.discoveryPips.setAttribute('aria-label', `${count} of ${total} treasures found`);
    if (this._discLit === count) return;
    this._discLit = count;
    this.discoveryChip?.classList.toggle('is-full', total > 0 && count >= total);
    this.discoveryChip?.classList.remove('pulse');
    void this.discoveryChip?.offsetWidth;
    this.discoveryChip?.classList.add('pulse');
  }

  /**
   * The basket: how many of each family a child is carrying. It only appears
   * once there is something in it, so an empty basket never adds clutter.
   */
  setBundles(bundles = {}) {
    this.bundleChip ||= document.getElementById('chip-bundles');
    if (!this.bundleChip) return;
    const kinds = ['petal', 'dust', 'mote'];
    let total = 0;
    let changed = false;
    for (const kind of kinds) {
      const el = this.bundleChip.querySelector(`b#bundle-${kind}`);
      const n = Math.max(0, Math.floor(Number(bundles?.[kind]) || 0));
      total += n;
      if (el && el.textContent !== String(n)) {
        el.textContent = String(n);
        el.parentElement?.classList.toggle('is-empty', n === 0);
        changed = true;
      }
    }
    // The basket and the tool share one slot, so the HUD stays at four chips.
    this.bundleChip.classList.toggle('hidden', total === 0);
    this.toolChip?.classList.toggle('hidden', total > 0);
    if (changed && total > 0) {
      this.bundleChip.classList.remove('pulse');
      void this.bundleChip.offsetWidth;
      this.bundleChip.classList.add('pulse');
    }
  }

  setStars(count, total = 5) {
    this.starSlots?.forEach((el, i) => {
      el.textContent = i < count ? '★' : '☆';
      el.classList.toggle('lit', i < count);
    });
    this.starSlots?.forEach((el, i) => {
      if (i >= total) el.style.display = 'none';
    });
  }

  setCrosshairHot(hot) {
    this.crosshair?.classList.toggle('is-hot', !!hot);
    this.crosshair?.classList.toggle('is-soft', !hot);
  }

  toast(text, icon = '\u2728', image = null) {
    if (!this.toastStack) return;
    // The same line twice in a row (three quick wishes) refreshes the card
    // instead of stacking a column of identical ones.
    if (this._toastEl && this._toastEl.isConnected && this._toastText === text) {
      this._restartToast(this._toastEl);
      return;
    }
    const el = document.createElement('div');
    el.className = 'toast';
    const badge = document.createElement('span');
    if (image) {
      const img = document.createElement('img');
      img.src = image;
      img.alt = '';
      img.style.width = '26px';
      img.style.height = '26px';
      img.style.display = 'block';
      badge.appendChild(img);
    } else {
      badge.textContent = icon;
    }
    const label = document.createElement('span');
    label.textContent = text;
    el.append(badge, label);
    this.toastStack.appendChild(el);
    // Three at a time is a feed; more than that is a wall.
    while (this.toastStack.children.length > 3) this.toastStack.firstElementChild?.remove();
    this._toastEl = el;
    this._toastText = text;
    this._restartToast(el);
  }

  _restartToast(el) {
    clearTimeout(this._toastTimer);
    this._toastTimer = setTimeout(() => {
      el.classList.add('out');
      setTimeout(() => el.remove(), 450);
    }, 2800);
  }

  fade(on) {
    return new Promise((resolve) => {
      this.fader?.classList.toggle('on', on);
      setTimeout(resolve, 520);
    });
  }

  setFadeImmediate(on) {
    this.fader?.classList.toggle('on', on);
  }

  showEnding(stats) {
    const panel = document.getElementById('ending');
    const list = document.getElementById('ending-stats');
    const text = document.getElementById('ending-text');
    if (list) {
      list.innerHTML = '';
      for (const [label, value] of stats) {
        const div = document.createElement('div');
        const b = document.createElement('b');
        b.textContent = value;
        const s = document.createElement('span');
        s.textContent = label;
        div.append(b, s);
        list.appendChild(div);
      }
    }
    if (text) text.textContent = 'Every light in the hollow is singing, and it is all because of you.';
    panel?.classList.remove('hidden');
  }

  hideEnding() {
    document.getElementById('ending')?.classList.add('hidden');
  }

  /** A round gold chip holding a drawn picture. Emoji never carry meaning here. */
  _chip(item, ringColor) {
    const el = document.createElement('span');
    el.className = 'upgrade-chip';
    el.title = item.name ?? '';
    if (ringColor) el.style.boxShadow = `0 0 0 3px ${ringColor}, 0 4px 12px rgba(38, 49, 79, 0.24)`;
    if (item.image) {
      const img = document.createElement('img');
      img.src = item.image;
      img.alt = item.name ?? '';
      img.style.width = '26px';
      img.style.height = '26px';
      img.style.display = 'block';
      el.appendChild(img);
    } else {
      el.textContent = item.icon ?? '';
    }
    return el;
  }

  /**
   * Keep the control legend honest: whatever the child just used is what the
   * chip names, and the repeat key hint only appears when there is a key.
   */
  /** The tool chip: which of the two tools is in the child's hands right now. */
  setTool(tool) {
    const info = tool === 'whisk'
      ? { shape: 'flower', name: 'Leafwhisk' }
      : { shape: 'star', name: 'Starbolt' };
    if (this.toolIcon) this.toolIcon.src = shapeDataUrl(info.shape, { size: 64 });
    if (this.toolName) this.toolName.textContent = info.name;
    if (this.toolChip) {
      this.toolChip.dataset.tool = tool;
      this.toolChip.setAttribute('aria-label', `Tool: ${info.name}`);
    }
    document.body.dataset.tool = tool;
  }

  setDevice(device) {
    const legend = legendFor(device);
    this.device = legend.id;
    if (this.controlsText) this.controlsText.textContent = legend.short;
    if (this.controlsChip) {
      this.controlsChip.dataset.device = legend.id;
      this.controlsChip.setAttribute('aria-label', `Controls: ${legend.label}`);
    }
    if (this.repeatKey) this.repeatKey.style.display = legend.repeatKey ? '' : 'none';
    if (this.repeatBtn) {
      this.repeatBtn.title = legend.repeatKey ? `Say it again (${legend.repeatKey})` : 'Say it again';
      this.repeatBtn.setAttribute('aria-keyshortcuts', legend.repeatKey ?? '');
    }
    document.body.dataset.device = legend.id;
  }

  _rowAfterUpgrades(key) {
    if (this[key]) return this[key];
    const row = document.createElement('div');
    row.className = 'upgrade-row hidden';
    row.id = key === 'shardRow' ? 'shard-row' : 'badge-row';
    const parent = this.upgradeRow?.parentElement;
    if (!parent) return null;
    parent.insertBefore(row, this.upgradeRow.nextSibling);
    this[key] = row;
    return row;
  }

  /** Small picture badges under the sparkle counter: what has been bought. */
  setUpgrades(items = []) {
    if (!this.upgradeRow) return;
    this.upgradeRow.innerHTML = '';
    for (const item of items) this.upgradeRow.appendChild(this._chip(item));
    this.upgradeRow.classList.toggle('hidden', items.length === 0);
  }

  /** The shard pouch: one drawn picture per shape waiting to be hung. */
  setShards(items = []) {
    const row = this._rowAfterUpgrades('shardRow');
    if (!row) return;
    row.innerHTML = '';
    row.setAttribute('aria-label', 'Star shards');
    for (const item of items) row.appendChild(this._chip(item));
    row.classList.toggle('hidden', items.length === 0);
  }

  /** Earned badges, e.g. the decorated Star Tree. */
  setBadges(items = []) {
    const row = this._rowAfterUpgrades('badgeRow');
    if (!row) return;
    row.innerHTML = '';
    for (const item of items) row.appendChild(this._chip(item, 'rgba(255, 214, 102, 0.95)'));
    row.classList.toggle('hidden', items.length === 0);
  }

  /**
   * B-10: a shelf of jars, not a page of prices. Each jar is a big painted
   * picture and a name/price that only Momo's voice supplies, so a child can
   * aim and zap without reading a word. The tiny line is an aria-live caption
   * for screen readers; it is never drawn on the shelf.
   */
  showShop({ items = [], sparkles = 0, line = '', handlers = {} } = {}) {
    this.shopHandlers = handlers;
    this.shelfHandlers = handlers;
    this.shopMode = 'shelf';
    this.shopPay?.classList.add('hidden');
    this.shopPay?.setAttribute('aria-hidden', 'true');
    this.shopItems?.classList.remove('hidden');
    this.shopItems?.setAttribute('aria-hidden', 'false');
    this._payState = null;
    this._renderShop(items, sparkles, line);
    this.shop?.classList.remove('hidden');
    this.shop?.setAttribute('aria-hidden', 'false');
    this.moveShopFocus(1);
  }

  /** B-16: open the coin tray for one jar, without leaving the shelf's input path. */
  showShopPayment({ item = null, price = 0, paid = 0, purse = 0, coins = [], line = '', image = null, handlers = {} } = {}) {
    if (!this.shop || !this.shopPay) return;
    this.shopHandlers = handlers;
    this.shopMode = 'pay';
    this._payState = { item, price, paid, purse, coins: [...coins] };
    this.shopItems?.classList.add('hidden');
    this.shopItems?.setAttribute('aria-hidden', 'true');
    this.shopPay.classList.remove('hidden');
    this.shopPay.setAttribute('aria-hidden', 'false');
    this.shopPay.classList.remove('settled', 'enough');
    this.payDemo?.classList.remove('done');
    if (this.payPicture) this.payPicture.src = image ?? shapeDataUrl(item?.shape ?? 'star', { size: 128 });
    this._renderPayTarget(price);
    this._buildPayCoins();
    this._renderPayBowl(coins);
    this._renderPayChange(0, false);
    this._updatePayMeter(paid, price);
    // A previous settled purchase disabled every coin; arm this bowl from the
    // current purse instead of inheriting the old tray's disabled buttons.
    for (const { value, disabled } of payCoinStates({ purse, paid })) {
      const coin = this.payCoins?.querySelector(`.shop-coin[data-value="${value}"]`);
      if (coin) {
        coin.disabled = disabled;
        coin.classList.remove('aimed');
      }
    }
    if (this.payTotal) {
      this.payTotal.textContent = String(paid);
      this.payTotal.setAttribute('aria-label', `${paid} sparkles counted`);
    }
    if (this.shopLine) this.shopLine.textContent = line;
    if (this.shopPurse) this.shopPurse.textContent = String(purse);
    this.payCoins?.querySelectorAll('.shop-coin').forEach((coin) => coin.classList.remove('aimed'));
    this.moveShopFocus(1);
  }

  /** A coin landed: update the total, the bowl and which coins still fit. */
  updateShopPayment({ paid = 0, price = 0, purse = 0, coins = null, change = 0, done = false, line = null } = {}) {
    if (!this.shopPay) return;
    this._payState = { ...(this._payState ?? {}), paid, price, purse, ...(coins ? { coins: [...coins] } : {}) };
    this._renderPayBowl(coins ?? this._payState.coins ?? paid);
    this._renderPayChange(change, done);
    this._updatePayMeter(paid, price);
    if (this.payTotal) {
      this.payTotal.textContent = String(paid);
      this.payTotal.setAttribute('aria-label', `${paid} sparkles counted`);
    }
    if (this.shopPurse) this.shopPurse.textContent = String(purse);
    if (line !== null && this.shopLine) this.shopLine.textContent = line;
    for (const { value, disabled } of payCoinStates({ purse, paid, done })) {
      const coin = this.payCoins?.querySelector(`.shop-coin[data-value="${value}"]`);
      if (coin) coin.disabled = disabled;
    }
    if (done) {
      this.payCoins?.querySelectorAll('.shop-coin.aimed').forEach((coin) => coin.classList.remove('aimed'));
      this.payBack?.focus({ preventScroll: true });
      return;
    }
    const aimed = this.payCoins?.querySelector('.shop-coin.aimed');
    if (!aimed || aimed.disabled) {
      const next = [...(this.payCoins?.querySelectorAll('.shop-coin:not(:disabled)') ?? [])][0];
      this.payCoins?.querySelectorAll('.shop-coin').forEach((coin) => coin.classList.remove('aimed'));
      next?.classList.add('aimed');
      next?.focus({ preventScroll: true });
    }
  }

  /** Show the change coins while Momo says the change line, then return to the shelf. */
  showShopChange({ change = 0, coins = null, line = '', image = null, purse = null } = {}) {
    if (!this._payState) return;
    const { paid, price, purse: oldPurse, coins: oldCoins } = this._payState;
    this.updateShopPayment({ paid, price, purse: purse ?? oldPurse, coins: coins ?? oldCoins, change, done: true, line });
    if (image && this.payPicture) this.payPicture.src = image;
    this.shopPay?.classList.add('settled');
    this.payDemo?.classList.add('done');
  }

  /** Leave the coin tray without buying anything. No penalty, no lost sparkles. */
  endShopPayment() {
    const focusId = this._payState?.item?.id ?? null;
    this.shopMode = 'shelf';
    this.shopHandlers = this.shelfHandlers;
    this.shopPay?.classList.add('hidden');
    this.shopPay?.setAttribute('aria-hidden', 'true');
    this.shopItems?.classList.remove('hidden');
    this.shopItems?.setAttribute('aria-hidden', 'false');
    this.shopPay?.classList.remove('settled', 'enough');
    if (this.payChange) {
      this.payChange.textContent = '';
      this.payChange.classList.add('hidden');
      this.payChange.classList.remove('exact');
    }
    this._payState = null;
    const jar = focusId ? this.shopItems?.querySelector(`.shop-jar[data-id="${focusId}"]`) : null;
    if (jar) {
      this.selectShopJar(focusId);
      jar.focus({ preventScroll: true });
    } else {
      this.moveShopFocus(1);
    }
  }

  _payCoinFace(value, kind = '') {
    const face = document.createElement('span');
    face.className = `pay-coin-face${kind ? ` ${kind}` : ''}`;
    face.dataset.value = String(value);
    face.textContent = String(value);
    face.setAttribute('aria-hidden', 'true');
    return face;
  }

  _renderPayTarget(price) {
    if (!this.payTarget) return;
    this.payTarget.textContent = '';
    for (const value of coinBreakdown(price)) this.payTarget.appendChild(this._payCoinFace(value, 'target'));
    this.payTarget.dataset.price = String(price);
    this.payTarget.setAttribute('aria-label', `${price} sparkles to count`);
  }

  _buildPayCoins() {
    if (!this.payCoins || this.payCoins.children.length) return;
    for (const value of COIN_VALUES) {
      const coin = document.createElement('button');
      coin.type = 'button';
      coin.className = 'shop-coin';
      coin.dataset.value = String(value);
      coin.setAttribute('aria-label', `${value} sparkle coin`);
      coin.appendChild(this._payCoinFace(value, 'button'));
      this.payCoins.appendChild(coin);
    }
  }

  _renderPayBowl(paidOrCoins) {
    if (!this.payBowl) return;
    const coins = Array.isArray(paidOrCoins) ? paidOrCoins : coinBreakdown(paidOrCoins);
    const total = coins.reduce((sum, value) => sum + value, 0);
    this.payBowl.textContent = '';
    for (const value of coins) this.payBowl.appendChild(this._payCoinFace(value, 'landed'));
    this.payBowl.dataset.total = String(total);
    this.payBowl.setAttribute('aria-label', `${total} sparkles in the bowl`);
  }

  _renderPayChange(change, done = false) {
    if (!this.payChange) return;
    this.payChange.textContent = '';
    this.payChange.classList.remove('exact');
    if (change > 0) {
      for (const value of coinBreakdown(change)) this.payChange.appendChild(this._payCoinFace(value, 'change'));
      this.payChange.classList.remove('hidden');
      return;
    }
    if (done) {
      const star = document.createElement('img');
      star.src = shapeDataUrl('star', { size: 64 });
      star.alt = '';
      this.payChange.appendChild(star);
      this.payChange.classList.add('exact');
      this.payChange.classList.remove('hidden');
      return;
    }
    this.payChange.classList.add('hidden');
  }

  _updatePayMeter(paid, price) {
    const pct = price > 0 ? Math.max(0, Math.min(100, Math.round((paid / price) * 100))) : 0;
    if (this.payFill) this.payFill.style.width = `${pct}%`;
    this.shopPay?.classList.toggle('enough', paid >= price && price > 0);
  }

  refreshShop({ items = [], sparkles = 0 } = {}) {
    if (!this.shopItems) return;
    const aimed = this.shopItems.querySelector('.shop-jar.aimed')?.dataset.id ?? null;
    this._renderShop(items, sparkles, null);
    if (aimed) this.selectShopJar(aimed);
  }

  /** Keep the hidden caption in step with the line Momo just spoke. */
  setShopLine(text = '') {
    if (this.shopLine && text !== null) this.shopLine.textContent = text;
  }

  _renderShop(items, sparkles, line) {
    if (!this.shopItems) return;
    if (line !== null && this.shopLine) this.shopLine.textContent = line;
    if (this.shopPurse) this.shopPurse.textContent = String(sparkles);
    this.shopItems.innerHTML = '';
    for (const item of items) {
      const jar = document.createElement('button');
      jar.type = 'button';
      jar.className = `shop-jar ${item.status}${item.owned ? ' owned' : ''}`;
      jar.dataset.id = item.id;
      jar.setAttribute(
        'aria-label',
        item.owned
          ? `${item.name}, yours already. Zap to hear Momo.`
          : `${item.name}, ${priceWords(item.price)} sparkles. Zap once to hear the price, twice to buy.`
      );

      const glow = document.createElement('span');
      glow.className = 'jar-glow';
      glow.setAttribute('aria-hidden', 'true');

      const lid = document.createElement('span');
      lid.className = 'jar-lid';
      lid.setAttribute('aria-hidden', 'true');

      const glass = document.createElement('span');
      glass.className = 'jar-glass';
      const img = document.createElement('img');
      img.className = 'jar-picture';
      img.src = item.image ?? shapeDataUrl(item.shape ?? 'star', { size: 128 });
      img.alt = '';
      img.draggable = false;
      glass.appendChild(img);

      const owned = document.createElement('span');
      owned.className = 'jar-owned';
      owned.setAttribute('aria-hidden', 'true');
      const star = document.createElement('img');
      star.src = shapeDataUrl('star', { size: 64 });
      star.alt = '';
      owned.appendChild(star);

      const call = document.createElement('span');
      call.className = 'jar-call';
      call.setAttribute('aria-hidden', 'true');

      jar.append(glow, lid, glass, owned, call);
      this.shopItems.appendChild(jar);
    }
  }

  /** Move the shelf aim with a pad or the arrow keys; ends wrap around. */
  moveShopFocus(step = 1) {
    const selector = this.shopMode === 'pay' ? '.shop-coin:not(:disabled)' : '.shop-jar';
    const list = this.shopMode === 'pay' ? this.payCoins?.querySelectorAll(selector) : this.shopItems?.querySelectorAll(selector);
    const targets = [...(list ?? [])];
    if (!targets.length) return;
    const current = targets.findIndex((el) => el.classList.contains('aimed'));
    const next = shopFocusStep(targets.length, current, step);
    targets.forEach((el, i) => el.classList.toggle('aimed', i === next));
    targets[next].focus({ preventScroll: true });
  }

  /** Zap whichever jar or coin is aimed; the first enabled target is a safe default. */
  zapShopFocus() {
    if (this.shopMode === 'pay') {
      const coin = this.payCoins?.querySelector('.shop-coin.aimed:not(:disabled)') ?? this.payCoins?.querySelector('.shop-coin:not(:disabled)');
      if (coin) this.shopHandlers.onCoin?.(Number(coin.dataset.value));
      return;
    }
    const jar = this.shopItems?.querySelector('.shop-jar.aimed') ?? this.shopItems?.querySelector('.shop-jar');
    if (jar) this.shopHandlers.onZap?.(jar.dataset.id);
  }

  selectShopJar(id) {
    for (const jar of this.shopItems?.querySelectorAll('.shop-jar') ?? []) {
      jar.classList.toggle('aimed', jar.dataset.id === id);
    }
  }

  /** A glassy bounce when a jar is zapped, so the tap has a visible answer. */
  zapJar(id) {
    const jar = this.shopItems?.querySelector(`.shop-jar[data-id="${id}"]`);
    if (!jar) return;
    jar.classList.remove('zapped');
    void jar.offsetWidth;
    jar.classList.add('zapped');
  }

  hideShop() {
    this.shopMode = 'shelf';
    this.shop?.classList.add('hidden');
    this.shop?.setAttribute('aria-hidden', 'true');
    this.shopPay?.classList.add('hidden');
    this.shopPay?.setAttribute('aria-hidden', 'true');
    this.shopPay?.classList.remove('settled', 'enough');
    this.shopItems?.classList.remove('hidden');
    this.shopItems?.querySelectorAll('.shop-jar').forEach((jar) => jar.classList.remove('aimed'));
    this.payCoins?.querySelectorAll('.shop-coin').forEach((coin) => coin.classList.remove('aimed'));
    this._payState = null;
    this.shopHandlers = {};
    this.shelfHandlers = {};
  }

  shakeShop(id) {
    const jar = this.shopItems?.querySelector(`.shop-jar[data-id="${id}"]`);
    if (!jar) return;
    jar.classList.remove('shake');
    void jar.offsetWidth;
    jar.classList.add('shake');
  }

  showPause(show, progressText = '') {
    const panel = document.getElementById('pause-screen');
    panel?.classList.toggle('hidden', !show);
    const p = document.getElementById('pause-progress');
    if (p) p.textContent = progressText;
  }
}
