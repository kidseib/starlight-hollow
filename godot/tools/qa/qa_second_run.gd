extends "res://tools/qa/qa_base.gd"

## The three second-run finds, proved on a real walk.
##
## Each zone in the three that measure strongest at play distance (cove, grove,
## words) has one secret that waits for that zone's star. The probe:
##   1. boots with no stars and checks the find is not in the world;
##   2. sets the zone's star, writes the save and travels in;
##   3. walks from the nearest proven spot to the find, and checks it pays,
##      leaves the world and puts its caption on the HUD;
##   4. reloads and checks it stays paid and does not come back.
##
## The walk is the proof of reachability: a position is not "findable" because a
## number was typed, only because the body got there with movement input.

const FINDS := {
	"grove": {
		"id": "grove-tin-kettle",
		"from": Vector3(17.6, -0.15, 21.4),
		"caption": "tin kettle",
	},
	"words": {
		"id": "words-paper-boat",
		"from": Vector3(2.4, 0.12, 31.4),
		"caption": "paper boat",
	},
	"cove": {
		"id": "cove-brass-button",
		"from": Vector3(-6.4, 0.6, 15.1),
		"caption": "brass button",
	},
}



func _scenario() -> void:
	await _wait_control()
	_watch_captions()
	# 1. No star: the find must be absent, so a first walk is not crowded.
	for zone: String in FINDS:
		await _go(zone, true)
		var spec: Dictionary = FINDS[zone]
		_check(not game.island.secrets.has(spec.id), "%s find is absent before its star" % zone)
	# 2. The stars land in the save, then each zone is entered again.
	for zone: String in FINDS:
		game.progress.stars[zone] = true
	game.progress.write()
	await _frames(6)
	for zone: String in FINDS:
		var spec: Dictionary = FINDS[zone]
		await _go(zone, true)
		_check(game.island.secrets.has(spec.id), "%s find is in the world after its star" % zone)
		var treasure := game.island.secrets.get(spec.id) as Node3D
		if treasure == null:
			continue
		await _capture(zone + "-find")
		# 3. Walk in from the nearest proven spot.
		explorer.global_position = Vector3(spec.from.x, game.island._ground_at(spec.from.x, spec.from.z) + 0.05, spec.from.z)
		explorer.velocity = Vector3.ZERO
		var at := treasure.global_position
		_aim_at(at)
		await _frames(4)
		var gap: float = explorer.global_position.distance_to(at)
		var started := Time.get_ticks_msec()
		var walked := await _walk_to(Vector3(at.x, at.y - 0.6, at.z), 1.2, 30.0)
		var walk_s := (Time.get_ticks_msec() - started) / 1000.0
		print("SECOND_RUN zone=%s find=%s from_gap=%.1f walked=%s walk_s=%.1f paid=%s" % [
			zone, spec.id, gap, str(walked), walk_s, str(game.progress.discoveries.has(spec.id)),
		])
		_check(walked, "%s find is reachable by walking (%.1f m, %.1f s)" % [zone, gap, walk_s])
		_check(game.progress.discoveries.has(spec.id), "%s find collects" % zone)
		_check(not game.island.secrets.has(spec.id), "%s find leaves the world" % zone)
		_check(await _heard_soon(spec.caption, 5.0, "SECOND_RUN"), "%s find caption on the HUD" % zone)
		await _capture(zone + "-find-paid")
	# 4. Reload: paid stays paid, and nothing returns.
	var paid: int = game.progress.discoveries.size()
	game.queue_free()
	await _frames(8)
	await _boot(true)
	await _wait_control()
	await _frames(10)
	for zone: String in FINDS:
		var spec: Dictionary = FINDS[zone]
		await _go(zone, true)
		_check(not game.island.secrets.has(spec.id), "%s find does not return after a reload" % zone)
	_check(game.progress.discoveries.size() == paid, "The reload keeps every paid find (%d)" % paid)


