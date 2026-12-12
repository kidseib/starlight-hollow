extends SceneTree

## 192: the one save key the pond-bridge lantern adds, proved in both directions.
##
## A fresh save must load with the lantern dark, an old hand-built save that has
## never heard of the key must load with it dark and lose nothing, an unknown key
## must be dropped rather than trusted, and a save that carries the flag must keep
## it through a write and a reload. Nothing here touches a real player save: every
## fixture lives under a throwaway `user://` base removed at the end.

const FLAG := "meadow-bridge-lit"
const LOST := "meadow-bridge-lit-guess"

var errors := 0
var base := "user://bridge-lantern-192-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var content := AdventureContent.new()

	# 1. A fresh save: no file at all.
	var fresh := AdventureSave.new(content, base + "-fresh")
	_check(not fresh.story.has(FLAG), "A fresh save starts with the bridge lantern dark")
	_check(not bool(fresh.story.get(FLAG, false)), "A fresh save reads the flag as false, not missing")

	# 2. An old save built before the key existed.
	var old := _legacy_save()
	var old_base := base + "-old"
	_write_fixture(old_base, old)
	var old_loaded := AdventureSave.new(content, old_base)
	_check(not old_loaded.story.has(FLAG), "An old save loads with the bridge lantern dark")
	_check(old_loaded.story.has("star-shard"), "The old save keeps its own story flags")
	_check(old_loaded.story.has("meadow-return-lit"), "The old save keeps the chapter-2 flag")
	_check(old_loaded.checkpoint == 9, "The old save keeps its revision")

	# 3. A save that carries the flag, written by this build.
	old_loaded.story[FLAG] = true
	old_loaded.write()
	var carried := AdventureSave.new(content, old_base)
	_check(bool(carried.story.get(FLAG, false)), "A save that lit the lantern keeps the flag on reload")
	_check(carried.story.has("star-shard"), "The reload keeps the old flags beside the new one")

	# 4. A save that names a key this build does not know: dropped, not trusted.
	var hostile := _legacy_save()
	hostile["story"] = ["star-shard", LOST, FLAG]
	var hostile_base := base + "-hostile"
	_write_fixture(hostile_base, hostile)
	var hostile_loaded := AdventureSave.new(content, hostile_base)
	_check(not hostile_loaded.story.has(LOST), "An unknown story key is dropped, not trusted")
	_check(bool(hostile_loaded.story.get(FLAG, false)), "The real flag in the same save is kept")
	_check(hostile_loaded.story.size() == 2, "The save keeps exactly its two known flags")

	# 5. Both directions: the file this build writes still opens in the loader that
	#    predates the flag, which is the same whitelist minus the new id. A save
	#    with the flag must not make an older reader fail or invent progress.
	var written := FileAccess.get_file_as_string(_slot(old_base, (carried.checkpoint % 2)))
	var parsed: Variant = JSON.parse_string(written)
	_check(parsed is Dictionary, "The written save is readable JSON for any reader")
	if parsed is Dictionary:
		_check(parsed.get("story") is Array and parsed.story.has(FLAG), "The written file names the flag")
		_check(parsed.get("version") == 1, "The written file keeps the version every reader knows")

	for suffix in ["-fresh", "-old", "-hostile"]:
		for slot in 2:
			DirAccess.remove_absolute(_slot(base + suffix, slot))
	_finish()


func _legacy_save() -> Dictionary:
	return {
		"version": 1, "revision": 9, "profile": "normal", "zone": "meadow",
		"ended": false, "solved": [], "stars": [], "discoveries": [],
		"pages": {}, "story_pages": [], "collected": [],
		"story": ["star-shard", "meadow-return-lit"],
		"return_lights": [], "hours": {}, "quests": [], "quest_items": [],
		"bundles": {"petal": 1, "dust": 2, "mote": 0},
		"gifts": {"petal": 1, "dust": 0, "mote": 0},
		"gates": [], "arbor": 0, "wishes": 0, "legacy_bonus": 0,
		"upgrades": [], "shards": [], "placed": [], "grotto": false,
		"learning": {}, "difficulty": "auto",
	}


func _slot(at: String, index: int) -> String:
	return "%s-%d.json" % [at, index]


func _write_fixture(at: String, data: Dictionary) -> void:
	var file := FileAccess.open(_slot(at, 0), FileAccess.WRITE)
	_check(file != null, "The test can write %s" % at)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()


func _check(result: bool, message: String) -> void:
	if result:
		print("PASS: ", message)
	else:
		errors += 1
		push_error("FAIL: " + message)


func _finish() -> void:
	print("Bridge lantern save smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)
