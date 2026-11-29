// Pip speaks through a baked clip when one exists, and otherwise through the
// installed Android voice (app) or Web Speech (browser). Subtitles remain
// visible if neither can speak.
import { Capacitor, registerPlugin } from '@capacitor/core';
import CLIPS from '../voice-clips.js';
import { lineForText } from '../dialogue.js';

const NICE_VOICES = [
  'google us english', 'samantha', 'karen', 'moira', 'tessa',
  'microsoft aria', 'microsoft jenny', 'microsoft zira', 'female',
];

export class Voice {
  constructor({ native = null, browser = globalThis } = {}) {
    this.browser = browser;
    this.native = native ?? (Capacitor.isNativePlatform() && Capacitor.getPlatform() === 'android'
      ? registerPlugin('StarlightVoice') : null);
    this.webSupported = !!browser.speechSynthesis && !!browser.SpeechSynthesisUtterance;
    this.supported = !!this.native || this.webSupported;
    this.enabled = true;
    this.voice = null;
    this.lastText = '';
    this.lastOpts = {};
    this.busy = false;
    this.token = 0;
    this.onSpeechStart = null;
    this.onSpeechEnd = null;
    this.onUnavailable = null;
    this.warnedUnavailable = false;
    this.clipCache = new Map();
    this.playingClip = null;
    this.pendingFinish = null;
    if (this.webSupported) {
      this._choose();
      browser.speechSynthesis.addEventListener?.('voiceschanged', () => this._choose());
    }
  }

  _choose() {
    if (!this.webSupported) return;
    const voices = this.browser.speechSynthesis.getVoices() || [];
    const english = voices.filter((v) => v.localService && (/^en[-_]?/i.test(v.lang) || /english/i.test(v.name)));
    let best = null;
    for (const key of NICE_VOICES) {
      best = english.find((v) => v.name.toLowerCase().includes(key));
      if (best) break;
    }
    this.voice = best || english[0] || null;
  }

  /** Speak a line. An interrupted line never fires its completion callback. */
  say(text, opts = {}) {
    if (!text) return;
    this.lastText = text;
    this.lastOpts = opts;
    if (!this.enabled) { opts.onEnd?.(); return; }
    const token = ++this.token;
    const { pitch = 1.08, rate = 0.92, interrupt = true } = opts;
    if (interrupt) this._stopEngines();
    this.busy = true;
    this.onSpeechStart?.();
    const finish = () => {
      if (token !== this.token) return;
      this.busy = false;
      this.onSpeechEnd?.();
      opts.onEnd?.();
    };
    // A baked clip beats any installed voice: same words, same warmth, every
    // device, no engine to configure. Everything unbaked keeps the old path.
    const clip = this._clipFor(text);
    if (clip && this._playClip(clip)) { this.pendingFinish = finish; return; }
    if (!this.supported) {
      this._warnUnavailable();
      finish();
      return;
    }
    if (this.native) {
      this.native.speak({ text, pitch, rate }).then(finish).catch((error) => {
        if (token !== this.token || error?.code === 'CANCELLED') return;
        // The Android app promises offline speech. A WebView fallback may use
        // a network voice or stay silent, so keep the subtitle and say why.
        this._warnUnavailable();
        finish();
      });
    } else {
      this._speakWeb(text, opts, finish);
    }
  }

  _speakWeb(text, opts, finish) {
    if (!this.webSupported) {
      this._warnUnavailable();
      finish();
      return;
    }
    try {
      const u = new this.browser.SpeechSynthesisUtterance(text);
      if (this.voice) u.voice = this.voice;
      u.lang = this.voice?.lang || 'en-US';
      u.pitch = opts.pitch ?? 1.08;
      u.rate = opts.rate ?? 0.92;
      u.volume = opts.volume ?? 1;
      u.onend = finish;
      u.onerror = () => { this._warnUnavailable(); finish(); };
      this.browser.speechSynthesis.speak(u);
    } catch {
      this._warnUnavailable();
      finish();
    }
  }

  /** The baked clip for this exact line, if the library has one. */
  _clipFor(text) {
    const line = lineForText(text);
    if (!line) return null;
    return CLIPS.clips?.[line.id] ?? null;
  }

  /**
   * Play a baked clip. Returns false (never throws) so the caller can fall back
   * to a speech engine — a missing file or a browser refusing autoplay must
   * never silence an instruction.
   */
  _playClip(clip) {
    if (typeof Audio !== 'function' || typeof document === 'undefined') return false;
    let audio = this.clipCache.get(clip.id);
    if (!audio) {
      try {
        audio = new Audio(new URL(clip.file, document.baseURI).href);
        audio.preload = 'auto';
        this.clipCache.set(clip.id, audio);
      } catch { return false; }
    }
    audio.onended = () => {
      if (this.playingClip === audio) this.playingClip = null;
      const finish = this.pendingFinish;
      this.pendingFinish = null;
      finish?.();
    };
    audio.onerror = () => {
      if (this.playingClip === audio) this.playingClip = null;
      const finish = this.pendingFinish;
      this.pendingFinish = null;
      this.clipCache.delete(clip.id);
      this._warnUnavailable();
      finish?.();
    };
    try {
      audio.currentTime = 0;
      const started = audio.play();
      started?.catch?.(() => {
        const finish = this.pendingFinish;
        this.pendingFinish = null;
        this.playingClip = null;
        finish?.();
      });
    } catch {
      this.pendingFinish = null;
      return false;
    }
    this.playingClip = audio;
    return true;
  }

  _warnUnavailable() {
    if (this.warnedUnavailable) return;
    this.warnedUnavailable = true;
    this.onUnavailable?.();
  }

  repeat() {
    if (this.lastText) this.say(this.lastText, { ...this.lastOpts, interrupt: true });
  }

  _stopEngines() {
    if (this.playingClip) {
      const clip = this.playingClip;
      this.playingClip = null;
      clip.onended = null;
      try { clip.pause(); clip.currentTime = 0; } catch { /* already gone */ }
    }
    if (this.native) this.native.stop().catch(() => {});
    if (this.webSupported) {
      try { this.browser.speechSynthesis.cancel(); } catch { /* no installed engine */ }
    }
  }

  stop() {
    ++this.token;
    this._stopEngines();
    if (this.busy) this.onSpeechEnd?.();
    this.busy = false;
  }

  setEnabled(on) {
    this.enabled = on;
    if (!on) this.stop();
  }

  warmUp() {
    // Android's TextToSpeech initialises in the native plugin. Web Speech can
    // need a silent utterance after the first user gesture.
    if (this.native || !this.webSupported) return;
    try {
      this.browser.speechSynthesis.cancel();
      const u = new this.browser.SpeechSynthesisUtterance(' ');
      u.volume = 0;
      this.browser.speechSynthesis.speak(u);
    } catch { /* subtitles still work */ }
  }

  /**
   * Coming back from the background: Android may have torn down the TTS engine
   * and the WebView may still believe an utterance is speaking. Drop the stale
   * channel (releasing the music duck) and let the caller repeat the line.
   */
  rearm() {
    ++this.token;
    const wasBusy = this.busy;
    this.busy = false;
    this._stopEngines();
    if (wasBusy) this.onSpeechEnd?.();
    if (this.webSupported) this.warmUp();
  }
}
