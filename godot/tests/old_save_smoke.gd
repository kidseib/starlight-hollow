extends SceneTree

## Load a hand-built 11.16-era save, then write and reload it once. The old
## `words-cat` key is deliberately present because the station and the Hollow
## Word Tree share it; this test proves the 11.17 Hollow ids do not appear, the
## old solved/page/discovery ledger survives, and a write/reload is idempotent.
## It does not claim the known single-key dual-row sparkle count is fixed.

const HOLLOW_IDS := [
	"hollow-lantern-pattern", "hollow-wish-count", "hollow-moon-word",
	"hollow-lantern-count", "hollow-bell-sequence", "hollow-moth-word",
]

var errors := 0
var base := "user://old-save-1117-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var old := {
		"version": 1,
		"revision": 9,
		"profile": "normal",
		"zone": "words",
		"ended": false,
		"solved": ["words-cat", "meadow-shape"],
		"stars": [],
		"discoveries": ["meadow-first-spark"],
		"pages": {},
		"story_pages": [],
		"collected": [],
		"story": ["star-shard"],
		"return_lights": [],
		"hours": {},
		"quests": [],
		"quest_items": [],
		"bundles": {"petal": 1, "dust": 2, "mote": 0},
		"gifts": {"petal": 1, "dust": 0, "mote": 0},
		"gates": [],
		"arbor": 0,
		"wishes": 0,
		"legacy_bonus": 0,
		"upgrades": [],
		"shards": [],
		"placed": [],
		"grotto": false,
		"learning": {
			"letters": {"attempts": 3, "misses": 1, "firstTry": 2},
			"words": {"attempts": 4, "misses": 2, "firstTry": 2},
			"numbers": {"attempts": 0, "misses": 0, "firstTry": 0},
			"patterns": {"attempts": 0, "misses": 0, "firstTry": 0},
			"memory": {"attempts": 0, "misses": 0, "firstTry": 0},
			"time": {"attempts": 0, "misses": 0, "firstTry": 0},
		},
		"difficulty": "auto",
	}
	var file := FileAccess.open(base + "-0.json", FileAccess.WRITE)
	_check(file != null, "The test can write an 11.16-era save")
	if file == null:
		_finish()
		return
	file.store_string(JSON.stringify(old))
	file.close()

	var content := AdventureContent.new()
	var loaded := AdventureSave.new(content, base)
	_check(loaded.checkpoint == 9, "The old save keeps its revision")
	_check(loaded.solved.has("words-cat"), "The old words-cat solve is kept")
	_check(loaded.solved.has("meadow-shape"), "The old Meadow solve is kept")
	_check(loaded.discoveries.has("meadow-first-spark"), "The old discovery is kept")
	_check(loaded.story.has("star-shard"), "The old story flag is kept")
	_check(loaded.bundles.petal == 1 and loaded.bundles.dust == 2, "The old basket is kept")
	_check(loaded.learning.words.attempts == 4, "The old learning record is kept")
	_check(loaded.solved.size() == 2, "The old solved ledger is not inflated")
	for id: String in HOLLOW_IDS:
		_check(not loaded.solved.has(id), "The old save does not invent %s" % id)
	var before_sparkles := loaded.sparkles()
	# Known, pre-existing identity collision: the one `words-cat` key matches
	# both the Words station (6) and the Hollow Word Tree (8). The risk document
	# explains why no migration can tell which row the player actually solved.
	print("KNOWN words-cat collision: one legacy key pays both rows (6 + 8); with the old Meadow solve this save reads %d sparkles. Not migrated." % before_sparkles)

	loaded.write()
	var reloaded := AdventureSave.new(content, base)
	_check(reloaded.checkpoint == 10, "The reload advances the checkpoint exactly once")
	_check(reloaded.solved.keys() == loaded.solved.keys(), "The reload keeps the same solved ids")
	_check(reloaded.discoveries.keys() == loaded.discoveries.keys(), "The reload keeps the same discoveries")
	_check(reloaded.story.keys() == loaded.story.keys(), "The reload keeps the same story flags")
	_check(reloaded.sparkles() == before_sparkles, "The reload pays no additional legacy reward")
	_check(reloaded.bundles == loaded.bundles, "The reload keeps the same basket")
	_check(reloaded.learning.words.firstTry == 2, "The reload keeps the same learning record")
	_check(reloaded.zone == "words", "The old zone is kept because its progress is still present")

	# A second literal fixture is a completed 11.16 campaign: every pre-Hollow
	# station and puzzle solved, all five stars, the ending, every quest and its
	# items. Loading it proves the endgame save still opens; the six new Hollow
	# ids must not be invented by the loader.
	var completed := _completed_save(content)
	var completed_base := base + "-completed"
	var completed_file := FileAccess.open(completed_base + "-0.json", FileAccess.WRITE)
	_check(completed_file != null, "The test can write an old completed save")
	if completed_file != null:
		completed_file.store_string(JSON.stringify(completed))
		completed_file.close()
		var old_completed := AdventureSave.new(content, completed_base)
		_check(old_completed.ended and old_completed.stars.size() == content.star_order.size(),
			"The old completed campaign keeps its five stars and ending")
		_check(old_completed.solved.size() == completed.solved.size(),
			"The old completed campaign keeps every solved lesson")
		_check(old_completed.return_lights.size() == content.star_order.size(),
			"The old completed campaign keeps its five return lights")
		_check(old_completed.quests.size() == completed.quests.size(),
			"The old completed campaign keeps every quest")
		_check(not old_completed.wishing_lights_complete(),
			"The pre-11.17 completed save does not invent a finished Hollow festival")
		for id: String in HOLLOW_IDS:
			_check(not old_completed.solved.has(id), "The completed save does not invent %s" % id)
		var completed_sparkles := old_completed.sparkles()
		old_completed.write()
		var completed_reload := AdventureSave.new(content, completed_base)
		_check(completed_reload.ended and completed_reload.stars.size() == content.star_order.size(),
			"The completed save still ends after a disk reload")
		_check(completed_reload.sparkles() == completed_sparkles,
			"The completed save pays no additional reward on reload")
		for slot in 2:
			DirAccess.remove_absolute("%s-%d.json" % [completed_base, slot])

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	_finish()


func _completed_save(content: AdventureContent) -> Dictionary:
	var solved: Array = []
	var discoveries: Array = []
	var gates: Array = []
	for zone_id: String in content.zones:
		if zone_id == "hollow":
			continue
		var zone: Dictionary = content.zones[zone_id]
		for lesson: Dictionary in zone.stations + zone.puzzles:
			if not solved.has(lesson.id):
				solved.append(lesson.id)
		for secret: Dictionary in zone.secrets:
			if not discoveries.has(secret.id):
				discoveries.append(secret.id)
			if secret.gate is Dictionary and not gates.has(secret.gate.id):
				gates.append(secret.gate.id)
	var quests: Array = []
	var quest_items: Array = []
	for quest: Dictionary in content.quests.values():
		quests.append(quest.id)
		for item: Dictionary in quest.get("items", []):
			quest_items.append(item.id)
		if quest.has("sluice"):
			gates.append(quest.sluice.id)
		for choice: Dictionary in quest.get("finale", {}).get("choices", []):
			gates.append(choice.id)
	return {
		"version": 1, "revision": 20, "profile": "normal", "zone": "meadow",
		"ended": true, "solved": solved, "stars": content.star_order.duplicate(),
		"discoveries": discoveries, "pages": {}, "story_pages": [],
		"collected": [], "story": ["star-shard", "star-planted"],
		"return_lights": content.star_order.duplicate(), "hours": {},
		"quests": quests, "quest_items": quest_items,
		"bundles": {"petal": 3, "dust": 3, "mote": 3},
		"gifts": {"petal": 3, "dust": 3, "mote": 3},
		"gates": gates, "arbor": 6, "wishes": 2, "legacy_bonus": 0,
		"upgrades": [], "shards": [], "placed": [], "grotto": false,
		"learning": {},
		"difficulty": "auto",
	}


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error("FAIL: " + message)


func _finish() -> void:
	print("Old save smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)
