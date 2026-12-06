extends SceneTree

## Every remix must keep exactly one correct answer, keep the row the same
## length, and never turn a wrong picture into a second correct one. The two
## authored fish/crab group stations keep their exact art because a numeral
## would no longer answer the spoken question.

var errors := 0
var catalog: AdventureContent


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	catalog = AdventureContent.new()
	var definitions: Array[Dictionary] = []
	for zone: Dictionary in catalog.zones.values():
		for spec: Dictionary in zone.stations:
			definitions.append(spec)
		for spec: Dictionary in zone.puzzles:
			definitions.append(spec)
	for spec: Dictionary in definitions:
		if str(spec.get("kind", "")) != "pick":
			continue
		var original: Array = spec.get("choices", [])
		var answers: Array = spec.get("answers", [])
		if original.is_empty() or answers.size() != 1:
			continue
		for seed_value in [1, 2, 3, 99, 2026]:
			var remixed := PuzzleVariety.remix(spec, original, seed_value)
			_check(remixed.size() == original.size(), "%s keeps its row length" % spec.id)
			var answer := str(answers[0])
			var hits := 0
			for choice: Dictionary in remixed:
				if str(choice.get("key", "")) == answer:
					hits += 1
			_check(hits == 1, "%s keeps exactly one correct answer" % spec.id)
			var keys := {}
			for choice: Dictionary in remixed:
				var key := str(choice.get("key", ""))
				_check(not keys.has(key), "%s does not duplicate a choice key" % spec.id)
				keys[key] = true
			if str(spec.get("subject", "")).to_lower().contains("compar"):
				for choice: Dictionary in remixed:
					var key := str(choice.get("key", ""))
					if key != answer and key.is_valid_int():
						_check(int(key) < int(answer), "%s keeps every wrong group smaller" % spec.id)

	# The fish/crab group stations use custom scene pictures that a numeral
	# cannot replace. They keep the same picture set, though the card order may
	# move so a child cannot memorise the middle slot.
	for id in ["cove-match", "cove-more"]:
		var spec := _find(definitions, id)
		if spec.is_empty():
			_check(false, "The authored scene station %s exists" % id)
			continue
		var same := true
		for seed_value in [1, 2, 3]:
			var remixed := PuzzleVariety.remix(spec, spec.choices, seed_value)
			if _set_signature(remixed) != _set_signature(spec.choices):
				same = false
		_check(same, "%s keeps its authored scene pictures" % id)

	# The word-sound question is a semantic trap: "sun" and "sock" both begin
	# with ssss. Its cards must not be replaced by another word.
	var sound := _find(definitions, "words-sound")
	if not sound.is_empty():
		for seed_value in [4, 8, 15]:
			var remixed := PuzzleVariety.remix(sound, sound.choices, seed_value)
			_check(_set_signature(remixed) == _set_signature(sound.choices), "words-sound keeps its exact words")

	# Arithmetic rows should visibly change: five loads must produce at least two
	# different pictures or orders. Counting is the clearest case because its
	# answer is fixed in the prompt.
	var count := _find(definitions, "falls-count")
	if not count.is_empty():
		var signatures := {}
		for seed_value in [1, 2, 3, 4, 5]:
			signatures[PuzzleVariety.signature(PuzzleVariety.remix(count, count.choices, seed_value))] = true
		_check(signatures.size() >= 2, "falls-count remixes across visits")

	# Pages are remixed per page, with the page's own answer preserved.
	var pages := _find(definitions, "words-story")
	if not pages.is_empty():
		for index in pages.rounds.size():
			var round_choices: Array = pages.rounds[index].choices
			var remixed := PuzzleVariety.remix(pages, round_choices, 77 + index, index)
			var answer := str(pages.rounds[index].answer)
			var hits := 0
			for choice: Dictionary in remixed:
				if str(choice.key) == answer:
					hits += 1
			_check(hits == 1, "words-story page %d keeps its answer" % index)

	print("Puzzle variety smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _set_signature(choices: Array) -> String:
	var parts: Array[String] = []
	for choice: Dictionary in choices:
		parts.append("%s:%d" % [str(choice.get("key", "")), int(choice.get("glyph", -1))])
	parts.sort()
	return ",".join(parts)


func _find(definitions: Array[Dictionary], id: String) -> Dictionary:
	for spec: Dictionary in definitions:
		if str(spec.get("id", "")) == id:
			return spec
	return {}


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
