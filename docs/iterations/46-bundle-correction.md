# Iteration 46 — packaged-bundle correction

The comparison table in `46-counting-cairn.md` first quoted a *source* build for
the "before" figure (986.3 kB, built without a baked manifest). Like for like,
both numbers should come from the packages a child actually downloads: beta.33's
APK bundle measured **1,070,091 B — 1045.0 kB raw, 279.5 kB gzip** — and
beta.35's **1,077,787 B — 1052.5 kB raw, 281.3 kB gzip**. That row now says so.
Every other number in the entry stands: 755/759 draw calls, 175 tests, 604 clips,
the clean-download proof and the 1,100 kB budget waiver.
