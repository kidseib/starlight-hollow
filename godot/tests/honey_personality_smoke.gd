extends SceneTree

## Honey's commentary is a caption with no baked clip, which is a different
## narration shape from every other line in the game. This asserts that shape,
## the writing bank's integrity and the no-repeat policy, because a green suite
## that never speaks a line is worthless for this feature.

const GAME := preload("res://world/meadow.tscn")

## Two of her pools are scenes, not banks: the confession at the Star Tree is
## three beats in a fixed order and its closer is a single line. Every other
## pool is ambient and needs enough lines that a child never hears the same one
## twice in a row.
const SCENE_POOLS := {"key": 3, "key_after": 1}

var errors := 0
var base := "user://honey-personality-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var writer := HoneyLines.new()
	var bank: Dictionary = writer.pools
	for event: String in bank:
		var pool: Array = bank[event]
		if SCENE_POOLS.has(event):
			_check(pool.size() == int(SCENE_POOLS[event]), "%s is a scene with %d beat(s) (%d)" % [event, SCENE_POOLS[event], pool.size()])
		else:
			_check(pool.size() >= 3, "%s has at least three lines (%d)" % [event, pool.size()])
		for entry: Array in pool:
			_check(entry.size() == 2, "%s entry is [text, face]" % event)
			_check(String(entry[0]).length() > 12, "%s line is a full sentence: %s" % [event, entry[0]])
			_check(Honey.FACES.has(String(entry[1])), "%s face %s exists" % [event, entry[1]])
			var lower := String(entry[0]).to_lower()
			for banned in ["good job", "yay", "well done", "great job"]:
				_check(not lower.contains(banned), "%s line avoids praise boilerplate" % event)

	for region in ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]:
		_check(bank.has(region), "%s has its own observations" % region)

	# Unseen lines come first: a pool of N must serve N distinct lines before a
	# repeat, otherwise a child hears the same joke twice in a row.
	var lines := HoneyLines.new()
	var seen := {}
	for i in 6:
		var entry := lines.pick("idle")
		seen[String(entry[0])] = true
	_check(seen.size() == 6, "idle serves six different lines before repeating (%d)" % seen.size())

	var game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(6)
	game._begin_play()
	await _frames(8)
	var honey: Honey = game.island.honey
	_check(is_instance_valid(honey), "the meadow has Honey")
	if not is_instance_valid(honey):
		_finish()
		return
	var heard: Array = []
	honey.spoke.connect(func(line: Array) -> void: heard.append(line))
	honey.quip("idle", true)
	await _frames(2)
	_check(heard.size() == 1, "a quip emits one narration line")
	if heard.size() == 1:
		var line: Array = heard[0]
		_check(line.size() == 2, "the line is [clip id, caption]")
		_check(String(line[1]).length() > 12, "the caption carries the writing")
		# A baked clip is preferred; an unbaked line falls back to the chirp with
		# an empty id, which the meadow already knows how to show.
		if String(line[0]).is_empty():
			_check(honey.lines.clip_id(String(line[1])) != "", "an unbaked line still has a stable clip id")
		else:
			var clip: AudioStream = load("res://assets/adventure_voice/%s.ogg" % line[0])
			_check(clip != null, "the clip id resolves to a real file")
			_check(clip.get_length() > 0.6, "the clip decodes with a sane duration (%.2fs)" % clip.get_length())
	_check(honey.face_name != "casual", "the quip changes her face (%s)" % honey.face_name)

	# A fumble joke follows the retry help instead of racing its cooldown: this
	# is the regression that made the feature silent in play.
	honey.cooldown = 0.0
	honey.quip_later("mistake", 0.01)
	await _frames(4)
	_check(heard.size() == 2, "a queued quip is spoken after the line before it (%d)" % heard.size())

	# The meadow drives this from the modal flag; nothing may be said over the
	# celebration book.
	honey.quip_enabled = false
	honey.cooldown = 0.0
	honey.quip("idle", true)
	await _frames(2)
	_check(heard.size() == 2, "a modal silences her (%d)" % heard.size())
	_finish()


func _frames(count: int) -> void:
	for i in count:
		await process_frame


func _check(condition: bool, label: String) -> void:
	if condition:
		return
	errors += 1
	printerr("FAIL " + label)


func _finish() -> void:
	print("QA honey_personality: %s" % ("PASS" if errors == 0 else "%d FAILURE(S)" % errors))
	quit(1 if errors > 0 else 0)
