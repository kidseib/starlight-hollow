extends SceneTree

var errors := 0
var base := "user://progression-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var content := AdventureContent.new()
	var save := AdventureSave.new(content, base)
	_check(not save.island_unlocked("grove"), "A new adventure starts with the first island asleep")
	_check(not save.island_unlocked("falls"), "Later islands stay asleep")
	save.solved["meadow-shape"] = true
	_check(not save.island_unlocked("grove"), "One meadow sign is not enough")
	save.solved["meadow-color"] = true
	_check(save.island_unlocked("grove"), "Both meadow signs wake Letterleaf Grove")
	_check(not save.island_unlocked("falls"), "Letterleaf must be finished before Tallybrook")
	save.stars["grove"] = true
	_check(save.island_unlocked("falls"), "A Grove Starberry wakes Tallybrook")
	_check(not save.island_unlocked("hollow"), "Lantern Hollow still needs a wish")
	save.wishes = 1
	_check(save.island_unlocked("hollow"), "A wish wakes Lantern Hollow")
	_check(save.next_island() == "falls", "The codex names the next unearned island")

	var late := AdventureSave.new(content, base + "-late")
	for lesson: Dictionary in content.zones["cove"].stations:
		late.solved[lesson.id] = true
	late.stars["cove"] = true
	_check(late.island_unlocked("cove"), "A legacy Starberry keeps its island reachable")
	late.zone = "cove"
	late.write()
	var reloaded := AdventureSave.new(content, base + "-late")
	_check(reloaded.zone == "cove", "A saved unlocked island survives reload")

	var legacy := AdventureSave.new(content, base + "-legacy")
	var first_word: Dictionary = content.zones["words"].stations[0]
	legacy.solved[first_word.id] = true
	legacy.zone = "words"
	legacy.write()
	var legacy_reload := AdventureSave.new(content, base + "-legacy")
	_check(legacy_reload.zone == "words", "An old save with island progress keeps its island")

	var hostile := AdventureSave.new(content, base + "-hostile")
	hostile.zone = "peaks"
	hostile.write()
	var corrected := AdventureSave.new(content, base + "-hostile")
	_check(corrected.zone == "meadow", "A hostile locked zone falls back to the meadow")

	for suffix in ["", "-late", "-legacy", "-hostile"]:
		for slot in 2:
			DirAccess.remove_absolute("%s%s-%d.json" % [base, suffix, slot])
	print("Progression smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check(condition: bool, description: String) -> void:
	if not condition:
		errors += 1
		push_error(description)
	else:
		print("PASS: ", description)
