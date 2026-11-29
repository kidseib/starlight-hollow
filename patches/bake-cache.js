  // transformers.js defaults its cache to `.cache/` inside its own package.
  // On a Windows runner that path came back `system error number 13`, the bake
  // died, and the package gate refused a voiceless build. Keep the model in the
  // workspace scratch dir, which is always writable.
  const HF_CACHE = new URL('.voice-cache/hf/', ROOT);
  mkdirSync(HF_CACHE, { recursive: true });
  try {
    const transformers = await import('@huggingface/transformers');
    transformers.env.cacheDir = fileURLToPath(HF_CACHE);
  } catch { /* kokoro-js resolves its own copy */ }

