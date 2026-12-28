// 649 colour pass: writes the five island palettes in godot/world/adventure/content.json.
// Run: FREEBUFF_BUN docs/qa/649/scripts/palettes_649.ts
import { readFileSync, writeFileSync } from "node:fs";

const path = "godot/world/adventure/content.json";
const content = JSON.parse(readFileSync(path, "utf8"));

const n = (hex: string) => parseInt(hex.replace("#", ""), 16);

// Each row: [skyTop, skyBottom, fog, ambient, sun, grassA, grassB, grassC, edge, trunk, leaf, leafAlt, crystal, accent]
const rows: Record<string, Record<string, string>> = {
  meadow: {
    skyTop: "#5cc4ff", skyBottom: "#fff0d2", fog: "#e8f6ff", ambient: "#fff0d6", sun: "#fff3c8",
    grassA: "#e3c98e", grassB: "#c7a56b", grassC: "#f2e2b8", edge: "#f6e8c6",
    trunk: "#9c7a52", leaf: "#3fbf9a", leafAlt: "#8fe8c8", crystal: "#9ffff0", accent: "#ffd166",
  },
  grove: {
    skyTop: "#2c6e58", skyBottom: "#b9d9a0", fog: "#cfe8c8", ambient: "#2e5a44", sun: "#ffd68a",
    grassA: "#2f7a4c", grassB: "#245f3d", grassC: "#7f9a4a", edge: "#55703f",
    trunk: "#5c4030", leaf: "#1f9a5c", leafAlt: "#9ab84a", crystal: "#b8ffd0", accent: "#ffcf6b",
  },
  falls: {
    skyTop: "#3aa8d8", skyBottom: "#eafcff", fog: "#f4fbff", ambient: "#d4f4ff", sun: "#f6fdff",
    grassA: "#3f9a5a", grassB: "#2c7a48", grassC: "#86c97a", edge: "#e9eff0",
    trunk: "#5a4a3c", leaf: "#26a87c", leafAlt: "#6fdca6", crystal: "#7fe8ee", accent: "#49d0d8",
  },
  peaks: {
    skyTop: "#4f63c8", skyBottom: "#e4ebff", fog: "#dfe6ff", ambient: "#aab6ff", sun: "#e6efff",
    grassA: "#b3bccb", grassB: "#8f9bb4", grassC: "#d8dfea", edge: "#e6ecf5",
    trunk: "#58607e", leaf: "#6f8fb5", leafAlt: "#a7c6e0", crystal: "#d6ecff", accent: "#b9d4ff",
  },
  words: {
    skyTop: "#b07840", skyBottom: "#fff4dc", fog: "#ffe9c4", ambient: "#ffe2b0", sun: "#ffd489",
    grassA: "#d9c08a", grassB: "#b89a62", grassC: "#efe0bc", edge: "#f2e6c8",
    trunk: "#4a3628", leaf: "#d9a24a", leafAlt: "#f0c878", crystal: "#ffe08a", accent: "#ffb347",
  },
};

for (const [zone, pal] of Object.entries(rows)) {
  const p = content.zones[zone].palette;
  for (const [key, hex] of Object.entries(pal)) {
    if (!(key in p)) throw new Error(`missing palette key ${zone}.${key}`);
    p[key] = n(hex);
  }
}

writeFileSync(path, JSON.stringify(content, null, 2) + "\n", "utf8");
console.log("palettes written for", Object.keys(rows).join(", "));
