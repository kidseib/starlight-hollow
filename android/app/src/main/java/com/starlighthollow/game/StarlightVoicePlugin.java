package com.starlighthollow.game;

import android.media.AudioAttributes;
import android.os.Handler;
import android.os.Looper;
import android.speech.tts.TextToSpeech;
import android.speech.tts.UtteranceProgressListener;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import java.util.Locale;
import java.util.Set;

/** Speaks Pip's lines through Android's installed, offline English voice. */
@CapacitorPlugin(name = "StarlightVoice")
public class StarlightVoicePlugin extends Plugin {
    private final Handler main = new Handler(Looper.getMainLooper());
    private TextToSpeech tts;
    private boolean initialized;
    private boolean ready;
    private PluginCall pending;
    private PluginCall speaking;
    private String speakingId;
    private long nextId;

    @Override
    public void load() {
        tts = new TextToSpeech(getContext().getApplicationContext(), status ->
            main.post(() -> {
                initialized = true;
                ready = status == TextToSpeech.SUCCESS && chooseOfflineEnglishVoice();
                if (pending != null) {
                    PluginCall call = pending;
                    pending = null;
                    if (ready) speakNow(call);
                    else call.reject("No offline English speech voice is installed", "VOICE_UNAVAILABLE");
                }
            })
        );
        tts.setOnUtteranceProgressListener(new UtteranceProgressListener() {
            @Override public void onStart(String id) {}
            @Override public void onDone(String id) { finish(id, null); }
            @Override public void onError(String id) { finish(id, "Speech could not be played"); }
        });
    }

    private boolean chooseOfflineEnglishVoice() {
        if (tts == null) return false;
        tts.setLanguage(Locale.US);
        Set<android.speech.tts.Voice> voices = tts.getVoices();
        android.speech.tts.Voice best = null;
        if (voices != null) {
            for (android.speech.tts.Voice candidate : voices) {
                String lang = candidate.getLocale().getLanguage();
                if (!"en".equals(lang) || candidate.isNetworkConnectionRequired()) continue;
                if (best == null || score(candidate) > score(best)) best = candidate;
            }
        }
        if (best == null) return false;
        if (tts.setVoice(best) == TextToSpeech.ERROR) return false;
        tts.setAudioAttributes(new AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_MEDIA)
            .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
            .build());
        return true;
    }

    private int score(android.speech.tts.Voice voice) {
        return voice.getQuality() * 10
            + (Locale.US.getCountry().equals(voice.getLocale().getCountry()) ? 5 : 0)
            - voice.getLatency();
    }

    @PluginMethod
    public void speak(PluginCall call) {
        main.post(() -> {
            String text = call.getString("text", "").trim();
            if (text.isEmpty()) { call.resolve(); return; }
            cancelCurrent();
            if (tts == null) {
                call.reject("Android speech service is unavailable", "VOICE_UNAVAILABLE");
            } else if (!initialized) {
                pending = call;
            } else if (!ready) {
                call.reject("No offline English speech voice is installed", "VOICE_UNAVAILABLE");
            } else {
                speakNow(call);
            }
        });
    }

    private void speakNow(PluginCall call) {
        float rate = call.getFloat("rate", 0.92f);
        float pitch = call.getFloat("pitch", 1.08f);
        tts.setSpeechRate(Math.max(0.75f, Math.min(1.15f, rate)));
        tts.setPitch(Math.max(0.9f, Math.min(1.2f, pitch)));
        speaking = call;
        speakingId = "pip-" + (++nextId);
        int result = tts.speak(call.getString("text", ""), TextToSpeech.QUEUE_FLUSH, null, speakingId);
        if (result == TextToSpeech.ERROR) finish(speakingId, "Speech could not be started");
    }

    private void finish(String id, String error) {
        main.post(() -> {
            if (!id.equals(speakingId) || speaking == null) return;
            PluginCall call = speaking;
            speaking = null;
            speakingId = null;
            if (error == null) call.resolve();
            else call.reject(error, "VOICE_FAILED");
        });
    }

    private void cancelCurrent() {
        if (pending != null) { pending.reject("Speech interrupted", "CANCELLED"); pending = null; }
        if (speaking != null) { speaking.reject("Speech interrupted", "CANCELLED"); speaking = null; speakingId = null; }
        if (tts != null) tts.stop();
    }

    @PluginMethod
    public void stop(PluginCall call) {
        main.post(() -> { cancelCurrent(); call.resolve(); });
    }

    @Override
    protected void handleOnDestroy() {
        cancelCurrent();
        if (tts != null) { tts.shutdown(); tts = null; }
        super.handleOnDestroy();
    }
}
