// Android suspends the WebView when the child switches apps, answers a call or
// presses home. Without this the game keeps playing in the background, the
// AudioContext is left suspended on return, and speech can be stuck mid-line.
// One place owns that transition so every platform behaves the same and the
// rules can be tested without a device.

export function attachLifecycle({ doc, win, game, audio, voice, onHidden, onVisible } = {}) {
  if (!doc?.addEventListener) return () => {};
  let away = false;

  const hide = () => {
    if (away) return;
    away = true;
    try {
      if (game?.state === 'play') game.pause();
    } catch { /* never let a pause trap the app */ }
    try { game?.flushProgress?.(); } catch { /* the save layer keeps the last good copy */ }
    onHidden?.();
  };

  const show = () => {
    if (!away) return;
    away = false;
    // A suspended context stays suspended until a gesture; this is the earliest
    // safe moment, and it is a no-op when audio was never started.
    try { audio?.resume?.(); } catch { /* silence is survivable */ }
    try { voice?.rearm?.(); } catch { /* subtitles still work */ }
    onVisible?.();
  };

  const onVisibility = () => (doc.hidden ? hide() : show());
  const listeners = [
    [doc, 'visibilitychange', onVisibility],
    [doc, 'freeze', hide],
    [doc, 'resume', show],
    [win, 'pagehide', hide],
    [win, 'pageshow', show],
  ].filter(([target, type]) => target?.addEventListener && type);

  for (const [target, type, fn] of listeners) target.addEventListener(type, fn);
  return () => {
    for (const [target, type, fn] of listeners) target.removeEventListener?.(type, fn);
  };
}
