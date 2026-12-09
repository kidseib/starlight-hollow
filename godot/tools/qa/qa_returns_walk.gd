extends "res://tools/qa/qa_base.gd"

## The return beats of all three opening zones, proved by walking.
##
## The child walks from the Meadow spawn to the Grove arch, through it, to the
## words arch, through it. Inside each zone the probe pays the secret, reads the
## caption from the HUD label, wakes the small lantern on the flag tick, walks
## to it, and reloads the save to prove no second payout. Stills are taken while
## the secret is still in the world and from where a child stands on the path.

const MEADOW_BELL := Vector3(11.0, -0.07, 20.9)
const MEADOW_LAMP := Vector3(-9.0, -2.0, 11.0)
const MEADOW_VIEW := Vector3(7.6, 0.0, 25.4)
const MEADOW_PATH := Vector3(-6.0, 0.0, 10.5)
const GROVE_STAR := Vector3(3.2, -0.1, 26.0)
const GROVE_LAMP := Vector3(-2.4, -0.1, 24.0)
const GROVE_VIEW := Vector3(0.0, -0.1, 31.0)
const GROVE_PATH := Vector3(-1.0, -0.1, 27.5)
const WORDS_PEBBLE := Vector3(3.0, 0.12, 26.5)
const WORDS_LAMP := Vector3(-2.2, 0.12, 24.5)
const WORDS_VIEW := Vector3(0.0, 0.12, 31.0)
const WORDS_PATH := Vector3(-1.0, 0.12, 27.5)

var captions: Array[String] = []
var watching := false


const IDS := {"meadow": "meadow-crate-bell", "grove": "grove-arch-star", "words": "words-gate-pebble"}


func _scenario() -> void:
	await _wait_control()
	_watch()
	await _beat("meadow", IDS["meadow"], MEADOW_BELL, MEADOW_LAMP, MEADOW_VIEW, MEADOW_PATH, "brass bell", "small lantern", true)
	await _travel_to("grove")
	await _beat("grove", IDS["grove"], GROVE_STAR, GROVE_LAMP, GROVE_VIEW, GROVE_PATH, "paper star", "paper lantern", false)
	await _travel_to("words")
	await _beat("words", IDS["words"], WORDS_PEBBLE, WORDS_LAMP, WORDS_VIEW, WORDS_PATH, "smooth pebble", "little lantern", false)
	await _reload_all()


func _beat(zone: String, secret_id: String, secret_at: Vector3, lamp_at: Vector3, view: Vector3, path_at: Vector3, secret_text: String, lamp_text: String, expect_dark: bool) -> void:
	print("RETURN %s zone_start at=%s" % [zone, str(game.explorer.global_position.round())])
	var lamp = game.island.opening_lamp
	_check(lamp != null, "%s opening lamp exists" % zone)
	if lamp == null:
		return
	if expect_dark:
		_check(not lamp.is_lit(), "%s lamp dark before the flag" % zone)
	else:
		# The beacon is already lit on this visit, so the zone's lamp must be
		# lit too: the lamp follows one global flag.
		_check(lamp.is_lit(), "%s lamp is lit because the beacon is" % zone)
	# The secret is in the world: frame it from where a child would see it.
	await _walk_to(view, 1.2, 15.0)
	await _turn_to(secret_at, 0.03)
	await _pitch_to(secret_at)
	await _seconds(0.3)
	print("RETURN %s still=%s on_screen=%s gap=%.1f" % [zone, zone + "-01-secret-before", str(_on_screen(secret_at)), game.explorer.global_position.distance_to(secret_at)])
	_check(_on_screen(secret_at), "%s secret is on screen before it pays" % zone)
	await _capture(zone + "-01-secret-before")

	var started := Time.get_ticks_msec()
	await _walk_to(secret_at, 1.2, 25.0)
	var walk_s := (Time.get_ticks_msec() - started) / 1000.0
	_check(game.progress.discoveries.has(secret_id), "%s secret paid by walking (%.1f s)" % [zone, walk_s])
	_check(not game.island.secrets.has(secret_id), "%s secret leaves the world" % zone)
	_check(await _heard(secret_text), "%s secret caption on the HUD" % zone)
	await _turn_to(secret_at, 0.03)
	await _pitch_to(secret_at)
	await _seconds(0.2)
	await _capture(zone + "-02-secret-after")

	# The lantern: dark from the path, then awake on the flag tick.
	await _walk_to(path_at, 1.0, 15.0)
	await _turn_to(Vector3(lamp_at.x, path_at.y, lamp_at.z), 0.03)
	await _pitch_to(lamp_at)
	await _seconds(0.3)
	print("RETURN %s lamp_before on_screen=%s gap=%.1f" % [zone, str(_on_screen(lamp_at)), game.explorer.global_position.distance_to(lamp_at)])
	_check(_on_screen(lamp_at), "%s lamp is on screen from the path" % zone)
	await _capture(zone + "-03-lamp-before")

	game.progress.story["star-lantern-lit"] = true
	game.progress.write()
	await _frames(6)
	lamp = game.island.opening_lamp
	_check(lamp.is_lit(), "%s lamp wakes on the flag tick" % zone)
	await _seconds(0.4)
	await _capture(zone + "-04-lamp-after")

	var lamp_started := Time.get_ticks_msec()
	var walked := await _walk_to(lamp.point(), 1.6, 20.0)
	var lamp_s := (Time.get_ticks_msec() - lamp_started) / 1000.0
	_check(walked and lamp_s < 20.0, "%s walk to the lamp is under 20 s (%.1f s)" % [zone, lamp_s])
	_check(lamp.is_reached(), "%s lamp answers the walk" % zone)
	_check(await _heard(lamp_text), "%s lamp caption on the HUD" % zone)


## One reload of the same save after all three zones: the child lands in the
## zone they left, every paid secret stays out of the world, every lamp stays
## lit, and walking each spot again pays nothing.
func _reload_all() -> void:
	var paid: int = game.progress.discoveries.size()
	game.queue_free()
	await _frames(8)
	await _boot(true)
	await _wait_control()
	await _frames(10)
	print("RETURN reload landed=%s paid=%d" % [game.island.id, paid])
	for zone: String in IDS:
		if game.island.id != zone:
			await _travel_to(zone)
		var lamp = game.island.opening_lamp
		_check(not game.island.secrets.has(IDS[zone]), "%s reload keeps the secret paid" % zone)
		_check(lamp != null and lamp.is_lit(), "%s reload keeps the lamp awake" % zone)
		# Walking the place again must not pay a second time.
		var at: Vector3 = MEADOW_BELL if zone == "meadow" else (GROVE_STAR if zone == "grove" else WORDS_PEBBLE)
		await _walk_to(at, 1.2, 20.0)
		await _seconds(0.2)
		_check(game.progress.discoveries.size() == paid, "%s walking it again pays nothing new" % zone)
	print("RETURN reload paid=%d discoveries=%d" % [paid, game.progress.discoveries.size()])

func _travel_to(zone: String) -> void:
	# The zones are a star: every island has one arch home to the Meadow, and the
	# Meadow has the six arches out. A child walks Grove -> Meadow -> Words.
	if _find_portal(zone) == null and game.island.id != "meadow":
		await _travel_to("meadow")
	var portal := _find_portal(zone)
	if portal == null:
		_check(false, "The %s arch is reachable" % zone)
		return
	await _walk_to(portal.global_position, 8.0, 40.0)
	print("RETURN travel=%s arch=%s" % [zone, str(portal.global_position.round())])
	game._travel(zone)
	await _seconds(1.8)
	await _frames(10)
	print("RETURN travel=%s landed=%s" % [zone, str(game.explorer.global_position.round())])


func _find_portal(destination: String) -> Node3D:
	for node in game.island.portals:
		var target := node as Node3D
		if target != null and String(target.get_meta("destination", "")) == destination:
			return target
	return null


func _on_screen(point: Vector3) -> bool:
	var camera := explorer.camera
	return camera.get_viewport().get_visible_rect().has_point(camera.unproject_position(point)) and not camera.is_position_behind(point)


func _wait_control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	print("RETURN control_after=%.2f s" % (waited / 60.0))


## Every distinct HUD caption the child could read. The found line and the
## mystery clue arrive a second apart, so this watches instead of sampling once.
func _watch() -> void:
	watching = true
	while watching:
		if is_instance_valid(game) and is_instance_valid(game.hud):
			var text: String = game.hud.caption.text
			if text != "" and (captions.is_empty() or captions[-1] != text):
				captions.append(text)
		await physics_frame


func _heard(text: String) -> bool:
	for seen in captions:
		if seen.contains(text):
			return true
	print("RETURN caption_missing=%s seen=%s" % [text, str(captions)])
	return false
