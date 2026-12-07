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

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	_finish()


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error("FAIL: " + message)


func _finish() -> void:
	print("Old save smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)
