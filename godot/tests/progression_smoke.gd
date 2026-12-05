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
	_check(not save.island_unlocked("hollow"), "Lantern Hollow starts asleep before either invitation")
	save.wishes = 1
	_check(save.island_unlocked("hollow") and not save.wishing_lights_complete(), "A first wish still opens Hollow before the campaign ending")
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

	var story_save := AdventureSave.new(content, base + "-story")
	for id: String in content.star_order:
		story_save.stars[id] = true
		for lesson: Dictionary in content.zones[id].stations:
			story_save.solved[lesson.id] = true
	story_save.ended = true
	story_save.story["story-grove-arrive"] = true
	story_save.story["invented-story"] = true
	story_save.return_lights["grove"] = true
	story_save.return_lights["invented-island"] = true
	story_save.write()
	var story_reload := AdventureSave.new(content, base + "-story")
	_check(story_reload.island_unlocked("hollow") and story_reload.wishes == 0, "A restored campaign opens Hollow without a garden wish")
	_check(story_reload.story.has("story-grove-arrive") and not story_reload.story.has("invented-story"), "Story flags are sanitised to authored lines")
	_check(story_reload.return_lights.has("grove") and story_reload.return_lights.size() == 1, "Return lights accept only real islands")
	_check(not story_reload.festival_ready(), "The festival waits for every return light")
	for id: String in content.star_order:
		story_reload.return_lights[id] = true
	_check(story_reload.festival_ready(), "Five return lights wake the festival")
	var hostile_lights := AdventureSave.new(content, base + "-hostile-lights")
	hostile_lights.return_lights["grove"] = true
	hostile_lights.write()
	var lights_reload := AdventureSave.new(content, base + "-hostile-lights")
	_check(lights_reload.return_lights.is_empty(), "Return lights cannot exist before the ending")

	var hostile_hours := AdventureSave.new(content, base + "-hours")
	hostile_hours.hours["meadow"] = "teatime"
	hostile_hours.hours["invented-island"] = "night"
	hostile_hours.write()
	var hours_reload := AdventureSave.new(content, base + "-hours")
	_check(hours_reload.hours.is_empty(), "Unknown hour keys are discarded on load")
	_check(hours_reload.hour_for("meadow") == "dawn", "An old save defaults to the island's authored hour")
	_check(not hostile_hours.set_hour("meadow", "teatime"), "An unknown hour cannot be selected")
	_check(hostile_hours.set_hour("meadow", "night") and hostile_hours.hour_for("meadow") == "night", "A known hour saves on its island")

	for suffix in ["", "-late", "-legacy", "-hostile", "-story", "-hostile-lights", "-hours"]:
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
