class_name MysteryTrail
extends RefCounted

## The mystery advances on the main path, never on optional secrets.
##
## Counting stars means every child who finishes an island moves the story, in
## any order, and a save that already finished five islands arrives at the
## confession without replaying anything. Hidden finds are a bonus: they add
## Honey's per-island clue lines and a running count, but they can never be the
## only way to reach the key.
##
## Stage 0: the tree is just dim. Stage 1: Honey is nervous (three islands).
## Stage 2: the confession and the key of starlight (five islands).

const HALF_AT := 3
const KEY_AT := 5


## 0, 1 or 2. `order` excludes the hollow itself from the count: its star is the
## finale's reward, not a step on the way there.
static func stage(stars: Dictionary, order: Array) -> int:
	var done := 0
	for island: Variant in order:
		var key := String(island)
		if key == "hollow":
			continue
		if stars.has(key):
			done += 1
	if done >= KEY_AT:
		return 2
	if done >= HALF_AT:
		return 1
	return 0


## Islands where at least one hidden find has been made. Distinct islands, not
## individual treasures: three finds on the meadow is one island's worth of
## clue, not three.
static func clue_islands(discoveries: Dictionary, zones: Dictionary) -> int:
	var islands := 0
	for zone_id: String in zones:
		var zone: Dictionary = zones[zone_id]
		for secret: Dictionary in zone.get("secrets", []):
			if discoveries.has(String(secret.get("id", ""))):
				islands += 1
				break
	return islands


## True when the key of starlight belongs in the world for this save.
static func key_earned(stars: Dictionary, order: Array) -> bool:
	return stage(stars, order) >= 2
