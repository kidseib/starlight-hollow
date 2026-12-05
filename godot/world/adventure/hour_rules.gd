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


static func default_for(content: AdventureContent, zone_id: String) -> String:
	if not content.zones.has(zone_id):
		return ORDER[0]
	var authored := str(content.zones[zone_id].get("hour_start", ORDER[0]))
	return authored if is_known(content, authored) else ORDER[0]
