extends SceneTree

## Headless proof of the Grove and Words return beats, one zone at a time.
##
## Boots the zone scene with its own save, walks with real input from the
## arrival, and reads the HUD caption the child sees. Prints one ZONE line per
## check; a failure makes the script exit 1.

const ZONES := {
	"grove": {"scene": "res://world/grove.tscn", "secret": "grove-arch-star", "at": Vector3(3.2, 0.0, 26.0), "lamp": Vector3(-2.4, 0.0, 24.0), "caption": "paper star", "lamp_text": "paper lantern"},
	"words": {"scene": "res://world/words.tscn", "secret": "words-gate-pebble", "at": Vector3(3.0, 0.0, 26.5), "lamp": Vector3(-2.2, 0.0, 24.5), "caption": "smooth pebble", "lamp_text": "little lantern"},
}

var fails := 0
var captions: Array[String] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	for zone: String in ZONES:
		await _one(zone)
	print("ZONE_RESULT fails=%d" % fails)
	quit(1 if fails > 0 else 0)


func _one(zone: String) -> void:
	var spec: Dictionary = ZONES[zone]
	var base := "user://zone-%s-%d" % [zone, Time.get_ticks_usec()]
	var game = await _boot(spec.scene, base)
	if game == null:
		_check(false, "%s boots" % zone)
		return
	await _frames(20)
	print("ZONE %s booted explorer=%s" % [zone, str(game.explorer != null)])
	# Watch every distinct HUD caption, because the found line and the mystery
	# quip can arrive a second apart.
	var seen: Array[String] = []
	var lamp = game.island.opening_lamp
	_check(lamp != null, "%s opening lamp exists" % zone)
	if lamp == null:
		game.queue_free()
		return
	_check(not lamp.is_lit(), "%s lamp dark before the flag" % zone)

	# Walk the secret with real input from where the child lands.
	var started := Time.get_ticks_msec()
	var at: Vector3 = spec.at
	await _walk(game, at, 1.2, 25.0, seen)
	var paid: bool = game.progress.discoveries.has(spec.secret)
	_check(paid, "%s secret paid by walking (%.1f s)" % [zone, (Time.get_ticks_msec() - started) / 1000.0])
	_check(not game.island.secrets.has(spec.secret), "%s secret leaves the world" % zone)
	_check(_heard(seen, spec.caption), "%s secret caption on the HUD" % zone)
	if not _heard(seen, spec.caption):
		print("ZONE %s captions=%s" % [zone, str(seen)])

	# The lantern must wake on the flag and answer within a short walk.
	game.progress.story["star-lantern-lit"] = true
	game.progress.write()
	await _frames(10)
	lamp = game.island.opening_lamp
	_check(lamp.is_lit(), "%s lamp wakes on the flag" % zone)
	var lamp_at: Vector3 = spec.lamp
	started = Time.get_ticks_msec()
	await _walk(game, lamp_at, 1.6, 20.0, seen)
	var seconds := (Time.get_ticks_msec() - started) / 1000.0
	_check(seconds < 20.0, "%s lamp walk under 20 s (%.1f s)" % [zone, seconds])
	_check(lamp.is_reached(), "%s lamp answers the walk" % zone)
	_check(_heard(seen, spec.lamp_text), "%s lamp caption on the HUD" % zone)
	if not _heard(seen, spec.lamp_text):
		print("ZONE %s captions=%s" % [zone, str(seen)])

	# Reload the same save: nothing pays twice.
	var paid_count: int = game.progress.discoveries.size()
	game.queue_free()
	await _frames(8)
	game = await _boot(spec.scene, base)
	await _frames(20)
	_check(not game.progress.discoveries.is_empty(), "%s reload keeps the save" % zone)
	_check(not game.island.secrets.has(spec.secret), "%s reload keeps the secret paid" % zone)
	_check(game.progress.discoveries.size() == paid_count, "%s reload pays nothing new" % zone)
	_check(game.island.opening_lamp != null, "%s reload rebuilds the lamp" % zone)
	game.queue_free()
	await _frames(4)


func _boot(scene_path: String, base: String):
	var game = load(scene_path).instantiate()
	game.save_base = base
	root.add_child(game)
	for i in 120:
		await physics_frame
		if game.explorer != null and game.explorer.active:
			break
	return game


func _walk(game, target: Vector3, stop: float, limit: float, seen: Array[String]) -> void:
	Input.action_press("forward")
	var started := Time.get_ticks_msec()
	var last := 0
	while (Time.get_ticks_msec() - started) / 1000.0 < limit:
		if game.hud.caption.text != "" and (seen.is_empty() or seen[-1] != game.hud.caption.text):
			seen.append(game.hud.caption.text)
		var offset: Vector3 = target - game.explorer.global_position
		if Vector2(offset.x, offset.z).length() < stop:
			break
		game.explorer.rotation.y = atan2(-offset.x, -offset.z)
		await physics_frame
		last = Time.get_ticks_msec()
	Input.action_release("forward")
	await physics_frame


func _heard(seen: Array[String], text: String) -> bool:
	for line in seen:
		if line.contains(text):
			return true
	return false


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	print("ZONE_PASS: %s" % label if ok else "ZONE_FAIL: %s" % label)
	if not ok:
		fails += 1
