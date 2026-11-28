/** Move every choice to a different existing slot after three misses. */
export function reshuffledSlots(slots, rng = Math.random) {
  if (slots.length < 2) return [...slots];
  const shift = 1 + Math.floor(Math.min(0.999999, Math.max(0, rng())) * (slots.length - 1));
  return slots.map((_, index) => slots[(index + shift) % slots.length]);
}
