extends "res://tools/qa/qa_base.gd"

## Piece 175: the first pass of the story.
##
## Proves, in one run: the opening hands over control inside ten seconds; every
## zone has one dark lantern with a baked line; lighting one writes its story
## flag, opens the next zone's way and moves the night by a measured amount;
## and the Eater's hum drops when the lantern catches.
##
## The lantern is paid by calling its own `_pay()` from the probe: the hold
## verb itself is the Meadow chapter-2 verb, unchanged. That is stated in the
## note; this probe measures the light, the text and the loop, not the hand.

const LINES := [
	"story-open-one", "story-open-two", "story-open-three", "story-open-four",
	"story-open-five", "story-first-wick", "moss-light-meadow", "moss-light-grove",
	"tally-light-falls", "tally-light-peaks", "boat-light-words", "boat-light-cove",
	"moss-light-hollow", "moss-leave-meadow", "moss-leave-grove",
	"tally-leave-falls", "tally-leave-peaks", "boat-leave-words", "boat-leave-cove",
]

var lines_seen: Array = []


func _scenario() -> void:
	if is_instance_valid(game.island):
		game.island.narrated.connect(func(line: Array) -> void: lines_seen.append(str(line[0])))
	var waited := 0
	while waited < 7200:
		if is_instance_valid(explorer) and explorer.active:
			break
		await physics_frame
		waited += 1
	print("STORY control waited_frames=%d ms=%d" % [waited, int(game.time_to_control_ms)])
	_check(game.time_to_control_ms > 0 and game.time_to_control_ms <= 10000,
		"Control arrives within 10 s of play (%d ms)" % int(game.time_to_control_ms))

	# Every zone has one lantern and one line per beat.
	var zones: Array = IslandRuntime.ZONE_LANTERNS.keys()
	_check(zones.size() == 7, "One story lantern per zone (%d)" % zones.size())
	var too_long: Array[String] = []
	for zone_id: String in zones:
		var spec: Dictionary = IslandRuntime.ZONE_LANTERNS[zone_id]
		for key in ["light", "leave"]:
			var line: Array = spec.get(key, [])
			if line.size() >= 2:
				var words := str(line[1]).split(" ", false).size()
				if words > 12:
					too_long.append("%s %s %d" % [zone_id, key, words])
	_check(too_long.is_empty(), "Every story line is 12 words or fewer (%s)" % str(too_long))
	var missing: Array[String] = []
	for id: String in LINES:
		if game.catalog.clip(id) == null:
			missing.append(id)
	_check(missing.is_empty(), "All %d story clips load from the pack (%s)" % [LINES.size(), str(missing)])

	var lantern = game.island.zone_lantern
	_check(is_instance_valid(lantern), "The Meadow has its story lantern")
	if not is_instance_valid(lantern):
		return
	_check(not lantern.is_lantern_lit(), "The Meadow lantern starts dark")
	var env: Environment = game.get_node("Air").environment
	var fog_before: float = env.fog_density
	var ambient_before: float = env.ambient_light_energy
	var hum_before: float = game.sound.eater.volume_db
	print("STORY before lit=%d fog=%.6f ambient=%.3f hum=%.1f unlocked_grove=%s" % [
		game.progress.story_lantern_count(), fog_before, ambient_before, hum_before,
		str(game.progress.island_unlocked("grove")),
	])
	_check(hum_before > -40.0, "The Eater hum runs while the lantern is dark (%.1f dB)" % hum_before)

	lantern._pay()
	await _seconds(2.2)
	var fog_after: float = env.fog_density
	var ambient_after: float = env.ambient_light_energy
	var hum_after: float = game.sound.eater.volume_db
	print("STORY after lit=%d fog=%.6f ambient=%.3f hum=%.1f unlocked_grove=%s line=%s" % [
		game.progress.story_lantern_count(), fog_after, ambient_after, hum_after,
		str(game.progress.island_unlocked("grove")), str(lines_seen),
	])
	_check(game.progress.story.get("lantern-meadow", false), "Lighting writes lantern-meadow")
	_check(game.progress.lantern_ways.get("grove", false), "Lighting opens the Grove way")
	_check(game.progress.island_unlocked("grove"), "island_unlocked follows the lantern")
	_check(fog_after < fog_before - 1e-7, "The fog thins (%.6f -> %.6f)" % [fog_before, fog_after])
	_check(ambient_after > ambient_before, "The ambient lifts (%.3f -> %.3f)" % [ambient_before, ambient_after])
	_check(hum_after < hum_before, "The hum drops when the lantern catches (%.1f -> %.1f dB)" % [hum_before, hum_after])
	_check("moss-light-meadow" in lines_seen, "The Meadow owner speaks on relight")
	# Leaving: the line is picked by travel, and only once.
	var leave: Array = game._leaving_line("meadow")
	_check(leave.size() >= 2 and str(leave[0]) == "moss-leave-meadow", "Leaving the Meadow has its line")
	_check(game._leaving_line("meadow").is_empty(), "The leaving line plays once")
	# A save round trip keeps both the flag and the way.
	game.progress.write()
	var reloaded := AdventureSave.new(game.catalog, game.save_base)
	reloaded.profile = game.profile
	_check(reloaded.zone_lantern_lit("meadow"), "A reloaded save keeps the lantern lit")
	_check(reloaded.island_unlocked("grove"), "A reloaded save keeps the way open")
	_check(reloaded.lantern_ways.get("grove", false), "A reloaded save keeps lantern_ways")
	print("STORY night_count=%d night_fog=%.6f night_ambient=%.3f" % [reloaded.story_lantern_count(), fog_after, ambient_after])
