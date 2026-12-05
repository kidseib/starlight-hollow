class_name HoneyLines
extends RefCounted

## Honey's writing, loaded from honey_lines.json so the same file feeds both the
## game and the voice bake. The clip id is derived from the text: editing a line
## changes its hash, which means the game asks for a clip that does not exist
## yet instead of silently playing the old recording over new words.
##
## Rules for anything added here:
## - She is a character, not a hint system. A line may tease, notice, worry,
##   boast or lie. It must never tell the player where to go or praise them for
##   standing still.
## - Never a baby-talk word, never "good job", never a worksheet.
## - Cozy-spooky: strange is funny, nothing is dangerous.
## - Keep a line speakable in roughly four seconds; the bake uses one voice.

const SOURCE := "res://world/adventure/honey_lines.json"

var voice := "af_sky"
var speed := 1.05
## event -> Array of [text, face]
var pools := {}
var _seen := {}
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()
	var raw := FileAccess.get_file_as_string(SOURCE)
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("HoneyLines: %s did not parse" % SOURCE)
		return
	voice = String((parsed as Dictionary).get("voice", voice))
	speed = float((parsed as Dictionary).get("speed", speed))
	var source_pools: Dictionary = (parsed as Dictionary).get("pools", {})
	for event: String in source_pools:
		var entries: Array = []
		for item: Dictionary in source_pools[event]:
			entries.append([String(item.get("text", "")), String(item.get("face", "casual"))])
		pools[event] = entries


## The same slug+hash the bake script writes, so a clip id is never a guess.
func clip_id(text: String) -> String:
	return "honey-%s-%s" % [slug(text), text.sha256_text().left(12)]


static func slug(text: String) -> String:
	var pattern := RegEx.create_from_string("[^a-z0-9]+")
	var cleaned := pattern.sub(text.to_lower(), "-", true)
	cleaned = cleaned.strip_edges().trim_prefix("-").trim_suffix("-")
	if cleaned.length() > 32:
		cleaned = cleaned.left(32).trim_suffix("-")
	return cleaned if not cleaned.is_empty() else "line"


## The whole pool in authoring order. Ambient lines are picked at random; a
## scene is not. The confession at the Star Tree is three beats that must arrive
## in the order they were written, so it reads this instead of `pick`.
func script(event: String) -> Array:
	return pools.get(event, [])


## Returns the next unused [text, face] for an event, falling back to idle.
## Unseen lines are served before any repeat, so a child hears the whole pool
## before the first joke comes back around.
func pick(event: String) -> Array:
	var pool: Array = pools.get(event, [])
	if pool.is_empty():
		pool = pools.get("idle", [])
	if pool.is_empty():
		return []
	var seen: Array = _seen.get(event, [])
	var choices: Array[int] = []
	for i in pool.size():
		if not seen.has(i):
			choices.append(i)
	if choices.is_empty():
		seen.clear()
		for i in pool.size():
			choices.append(i)
	var index: int = choices[_rng.randi_range(0, choices.size() - 1)]
	seen.append(index)
	_seen[event] = seen
	return pool[index]
