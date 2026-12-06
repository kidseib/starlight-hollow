class_name PuzzleVariety
extends RefCounted

## Children replay the same five islands many times. A fixed answer row turns
## every visit into the same picture hunt, so the row is remixed on every load:
## the spoken question and its correct picture never change, while the wrong
## pictures and the card order do. Only choices with authored, countable art are
## varied; custom group pictures and word-sound questions keep their exact
## authored distractors because another pool word could accidentally be right.

## Numeral + dot cards from glyph page 0. Every entry is a complete picture of
## its number, so a new distractor never needs a new asset or a new voice clip.
const NUMBER_GLYPHS := {
	"1": 54, "2": 53, "3": 55, "4": 48, "5": 47, "6": 49, "7": 51,
	"8": 63, "10": 64, "13": 62, "14": 67, "15": 65, "16": 57,
	"17": 58, "18": 59, "19": 60, "20": 61,
}
const SHAPE_GLYPHS := {
	"triangle": 10, "circle": 77, "square": 76, "star": 70,
	"flower": 72, "moon": 168, "leaf": 85,
}
## The dot/numeral cards are interchangeable as wrong answers. The berry and
## fish groups (43-45, 158-162) are deliberately absent: those pictures carry a
## specific authored scene and swapping them would weaken the question.
const SAFE_NUMBER_GLYPHS := [43, 44, 45, 47, 48, 49, 51, 53, 54, 55, 63]
const SHAPE_KEYS := ["triangle", "circle", "square", "star", "flower", "moon", "leaf"]


## Returns a copy of `choices` with the correct answer preserved exactly once,
## safe fresh distractors where the question allows them, and a new card order.
static func remix(definition: Dictionary, choices: Array, seed_value: int, round_index := 0) -> Array:
	var original := choices.duplicate(true)
	if original.size() < 2 or str(definition.get("kind", "")) not in ["pick", "pages"]:
		return _shuffled(original, seed_value)
	var answers := _answers_for(definition, round_index)
	if answers.size() != 1:
		return _shuffled(original, seed_value)
	var answer_key := str(answers[0])
	var correct: Array = []
	var wrongs: Array = []
	for choice: Dictionary in original:
		if str(choice.get("key", "")) == answer_key:
			correct.append(choice)
		else:
			wrongs.append(choice)
	if correct.size() != 1:
		return _shuffled(original, seed_value)
	var family := _family(original)
	if family.is_empty():
		return _shuffled(original, seed_value)
	var candidates := _candidates(family, answer_key, original, definition)
	if candidates.is_empty():
		return _shuffled(original, seed_value)
	var picked: Array = []
	var used := {answer_key: true}
	for candidate: Dictionary in candidates:
		if picked.size() >= original.size() - 1:
			break
		var key := str(candidate.get("key", ""))
		if used.has(key):
			continue
		used[key] = true
		picked.append(candidate.duplicate(true))
	# A tiny pool must never shorten the row. Keep authored wrong cards as the
	# fallback; they are already valid for this exact spoken question.
	for choice: Dictionary in wrongs:
		if picked.size() >= original.size() - 1:
			break
		var key := str(choice.get("key", ""))
		if used.has(key):
			continue
		used[key] = true
		picked.append(choice.duplicate(true))
	var result: Array = [correct[0].duplicate(true)]
	result.append_array(picked)
	while result.size() < original.size():
		result.append(wrongs[result.size() % wrongs.size()].duplicate(true))
	return _shuffled(result, seed_value + 17)


## A stable, order-independent fingerprint used by tests and QA evidence.
static func signature(choices: Array) -> String:
	var parts: Array[String] = []
	for choice: Dictionary in choices:
		parts.append("%s:%d" % [str(choice.get("key", "")), int(choice.get("glyph", -1))])
	return ",".join(parts)


static func _answers_for(definition: Dictionary, round_index: int) -> Array:
	if str(definition.get("kind", "")) == "pages":
		var rounds: Array = definition.get("rounds", [])
		if round_index >= 0 and round_index < rounds.size():
			return [rounds[round_index].get("answer", "")]
		return []
	return definition.get("answers", [])


## "number" only when every card is a countable dot/numeral picture. "shape"
## only when every card is one of the authored shape glyphs.
static func _family(choices: Array) -> String:
	var family := ""
	for choice: Dictionary in choices:
		var key := str(choice.get("key", ""))
		var glyph := int(choice.get("glyph", -1))
		var this_family := ""
		if NUMBER_GLYPHS.has(key) or key.is_valid_int():
			if int(choice.get("glyph", -1)) in SAFE_NUMBER_GLYPHS:
				this_family = "number"
		if SHAPE_GLYPHS.has(key) and glyph == int(SHAPE_GLYPHS[key]):
			this_family = "shape"
		if this_family.is_empty():
			return ""
		if family.is_empty():
			family = this_family
		elif family != this_family:
			return ""
	return family


static func _candidates(family: String, answer_key: String, original: Array, definition: Dictionary) -> Array:
	var pool: Array = []
	var answer_number := int(answer_key) if answer_key.is_valid_int() else -1
	var comparing := str(definition.get("subject", "")).to_lower().contains("compar") \
		or str(definition.get("id", "")).ends_with("-more")
	if family == "number" and answer_number > 0:
		var numbers: Array = NUMBER_GLYPHS.keys()
		numbers.sort_custom(func(a: String, b: String) -> bool: return int(a) < int(b))
		for key: String in numbers:
			var value := int(key)
			if value == answer_number:
				continue
			# "Which group has more?" needs every wrong card to be smaller; a
			# larger distractor would be a second correct answer.
			if comparing and value > answer_number:
				continue
			# Keep wrong cards close to the question: a group of sixteen beside
			# "how many is five?" is not a plausible count for a young child.
			if not comparing and (value < answer_number - 3 or value > answer_number + 3):
				continue
			pool.append({"key": key, "glyph": int(NUMBER_GLYPHS[key])})
	elif family == "shape":
		for key: String in SHAPE_KEYS:
			if key != answer_key:
				pool.append({"key": key, "glyph": int(SHAPE_GLYPHS[key])})
	# Prefer cards that are not already in the row, then keep the authored ones
	# available as the short-pool fallback. The caller shuffles with the seed.
	var fresh: Array = []
	var seen := {}
	for choice: Dictionary in original:
		seen[str(choice.get("key", ""))] = true
	for item: Dictionary in pool:
		if not seen.has(str(item.key)):
			fresh.append(item)
	for item: Dictionary in pool:
		if seen.has(str(item.key)):
			fresh.append(item)
	return fresh


static func _shuffled(items: Array, seed_value: int) -> Array:
	var result := items.duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for index in range(result.size() - 1, 0, -1):
		var swap := rng.randi_range(0, index)
		var hold: Variant = result[index]
		result[index] = result[swap]
		result[swap] = hold
	return result
