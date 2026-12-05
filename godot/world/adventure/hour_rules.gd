class_name HourRules
extends RefCounted
## The seven authored hours of Starlight Hollow. Every island starts at one of
## these and its hourglass can walk the whole ring. Keeping the order and
## validation here means the save, the atmosphere and the tests agree without
## repeating string lists.

const ORDER := ["dawn", "green-noon", "mist", "golden", "dusk", "low-tide", "night"]


static func is_valid(key: String) -> bool:
	return ORDER.has(key)


## One owner for the save's validity rule: the key is in the ring and the
## shipped content actually authored it. The save and the atmosphere both use
## this, so they cannot disagree about what an hour is.
static func is_known(content: AdventureContent, key: String) -> bool:
	return is_valid(key) and content.hours.has(key)


static func next(key: String) -> String:
	var index := ORDER.find(key)
	if index < 0:
		return ORDER[0]
	return ORDER[(index + 1) % ORDER.size()]


## A secret may name one hour (`hour`) or a set of hours (`hours`). Both are
## windows on the same ring; a secret with neither is always visible. The
## runtime, the authoring validation and the tests read the same rule, so a
## two-hour find cannot be visible in one place and hidden in another.
static func window(spec: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var single := str(spec.get("hour", ""))
	if not single.is_empty():
		out.append(single)
	var many: Variant = spec.get("hours", [])
	if many is Array:
		for entry: Variant in many:
			var key := str(entry)
			if not key.is_empty() and not out.has(key):
				out.append(key)
	return out


static func visible_at(spec: Dictionary, current: String) -> bool:
	var keys := window(spec)
	return keys.is_empty() or keys.has(current)


static func window_is_valid(spec: Dictionary) -> bool:
	# `window()` is forgiving for the runtime, but authoring is not: a bare
	# string instead of an array, or a blank entry, would silently become an
	# always-visible secret. Reject the shape before checking the keys.
	if spec.has("hour"):
		var single: Variant = spec["hour"]
		if not (single is String) or str(single).is_empty():
			return false
	if spec.has("hours"):
		var many: Variant = spec["hours"]
		if not (many is Array) or many.is_empty():
			return false
		for entry: Variant in many:
			if not (entry is String) or str(entry).is_empty():
				return false
	for key: String in window(spec):
		if not is_valid(key):
			return false
	return true


static func default_for(content: AdventureContent, zone_id: String) -> String:
	if not content.zones.has(zone_id):
		return ORDER[0]
	var authored := str(content.zones[zone_id].get("hour_start", ORDER[0]))
	return authored if is_known(content, authored) else ORDER[0]
