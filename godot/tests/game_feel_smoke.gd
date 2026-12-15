extends SceneTree

## Piece 331 focused headless check for the first-five-minutes feel pass:
## orb take snap/flash/chime, HUD star flight and bump, 3-in-a-row streak,
## idle diegetic guide, and the relight/portal beat with camera hold and return.
## Audio runs on the Dummy driver, so this checks what the code asked to play
## (`sound_plays`, `last_sound`, `AdventureSound.last_effect`) and never claims
## anything was heard.

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var errors := 0
var base := "user://game-feel-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	if not ok:
		errors += 1
	print(("PASS  " if ok else "FAIL  ") + what)


func _seconds(s: float) -> void:
	await create_timer(s).timeout


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(50)
	explorer = game.explorer
	_check(explorer != null and explorer.active, "The Meadow is playing with an active explorer")
	if explorer == null or not is_instance_valid(game.island):
		print("Game feel smoke: %d failure(s)" % (errors + 1))
		quit(1)
		return
	if explorer.third_person:
		explorer.toggle_view()
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _frames(20)
	game._refresh_status()
	var hud = game.hud
	var fun = game.island.get("fun_pass")
	_check(is_instance_valid(hud), "The HUD exists")
	_check(is_instance_valid(fun), "The Meadow FunPass exists")
	if not is_instance_valid(hud) or not is_instance_valid(fun):
		print("Game feel smoke: %d failure(s)" % (errors + 1))
		quit(1)
		return
	_check(hud.pickup_zone == "meadow", "HUD tally is synced to the Meadow (%s)" % str(hud.pickup_zone))

	# --- orb take: flash, overshoot pop, rising chime -----------------------
	var first: Node3D = fun.pickups[0].node
	fun._take_pickup(0)
	var flash_seen := false
	for slot in fun._flash_slots:
		if is_instance_valid(slot) and slot.visible:
			flash_seen = true
	_check(flash_seen, "First take turns on a pooled flash at once")
	_check(fun.sound_plays == 1, "First take asks the chime to play (%d)" % fun.sound_plays)
	_check(fun.last_sound.contains("fun-chime") and fun.last_sound.contains("pitch=1.00") and fun.last_sound.contains("dur="), "Take sound log names the rising chime (%s)" % fun.last_sound)
	await _seconds(0.12)
	_check(first.scale.x >= 1.20, "Orb pop overshoots scale (%.2f)" % first.scale.x)
	_check(first.visible, "Orb is still visible at the pop peak")
	await _seconds(0.38)
	_check(not first.visible, "Orb pop hides before a portal exit can fire")
	_check(hud.star_flights_started == 1, "First take launches one HUD star (%d)" % hud.star_flights_started)

	# --- two more quick takes: 3-in-a-row streak ----------------------------
	fun._take_pickup(1)
	await _seconds(0.12)
	fun._take_pickup(2)
	_check(fun.taken_count == 3, "Three orbs are taken (%d)" % fun.taken_count)
	_check(fun.streak == 3 and fun.last_streak >= 3, "Three quick takes build a 3 streak (%d)" % fun.streak)
	_check(fun.sound_plays == 3, "Every take asks a sound to play (%d)" % fun.sound_plays)
	_check(fun.last_sound.contains("2637.0") and fun.last_sound.contains("pitch=1.10"), "Streak take uses the higher 5-note chime at raised pitch (%s)" % fun.last_sound)
	_check(fun.sound_log.size() == 3, "All three take sounds are logged (%d)" % fun.sound_log.size())
	var max_burst := 0
	for item in fun.pickups:
		if item.taken:
			continue
		max_burst = int(fun.burst.amount)
	_check(max_burst >= 21, "Streak take raises the sparkle burst size (%d)" % max_burst)
	await _seconds(0.85)
	_check(hud.star_flights_landed == 3, "All three stars land on the HUD (%d)" % hud.star_flights_landed)
	_check(hud.tally_bumps == 3, "Each landing bumps the counter (%d)" % hud.tally_bumps)
	_check(hud.pickup_tally == 3, "HUD tally reads three (%d)" % hud.pickup_tally)
	_check(hud.streak_text == "3 in a row!", "HUD shows the 3-in-a-row flourish (%s)" % hud.streak_text)
	_check(hud.streak_timer > 0.0, "Streak flourish has a short life (%.2f s)" % hud.streak_timer)

	# --- idle diegetic guide toward the next orb ----------------------------
	var pulses_before: int = fun.guide_pulses
	explorer.global_position = game.spawn.origin + Vector3.UP * 0.08
	explorer.velocity = Vector3.ZERO
	await _seconds(4.4)
	_check(fun.guide_pulses > pulses_before, "Standing still ~4 s emits one guide sparkle (%d)" % (fun.guide_pulses - pulses_before))
	_check(fun.last_sound.contains("fun-guide-chime"), "Guide sparkle asks its soft chime to play (%s)" % fun.last_sound)

	# --- relight and portal beat --------------------------------------------
	var lantern = game.island.zone_lantern
	_check(lantern != null and not lantern.is_lantern_lit(), "The Meadow lantern starts dark")
	if lantern != null:
		var beat_starts: int = explorer.beat_look_starts
		lantern._pay(true)
		_check(lantern.is_lantern_lit(), "The lantern lights on the hold's pay")
		_check(lantern.relights == 1, "The relight fires once (%d)" % lantern.relights)
		_check(lantern.flash_ring != null and lantern.flash_ring.visible, "The relight ring is visible at the start of the beat")
		_check(lantern.ring_mat != null and lantern.ring_mat.albedo_color.a > 0.6, "The relight ring starts bright (%.2f)" % (lantern.ring_mat.albedo_color.a if lantern.ring_mat != null else 0.0))
		_check(lantern.relight_burst != null and lantern.relight_burst.visible, "The relight sparkle burst is on")
		_check(game.sound != null and game.sound.last_effect == "relight", "The relight sound is asked for (%s)" % (game.sound.last_effect if game.sound != null else "-"))
		_check(game.island.portal_open_events >= 1, "A portal opens on the relight (%d)" % game.island.portal_open_events)
		var pulsed := false
		for portal in game.island.portals:
			if float(portal.get_meta("open_pulse", -1.0)) >= 0.0:
				pulsed = true
		_check(pulsed, "The newly open portal starts a ring pulse")
		_check(explorer.beat_look_starts == beat_starts + 1, "The real hold starts a camera beat (%d)" % explorer.beat_look_starts)
		_check(explorer.beat_look_time > 0.6, "The camera beat holds for its beat (%.2f s)" % explorer.beat_look_time)
		var locked_start: Vector3 = explorer.global_position
		Input.action_press("forward")
		await _seconds(0.35)
		_check(explorer.global_position.distance_to(locked_start) < 0.35, "Movement rests during the camera beat (%.2f m)" % explorer.global_position.distance_to(locked_start))
		Input.action_release("forward")
		_check(explorer.beat_look_time > 0.0, "The camera beat is still holding at 0.35 s")
		await _seconds(1.10)
		_check(explorer.beat_look_time <= 0.0 and explorer.beat_look_ends >= 1, "Control returns when the beat ends (left %.2f s, ends %d)" % [explorer.beat_look_time, explorer.beat_look_ends])
		_check(lantern.flash_ring != null and not lantern.flash_ring.visible, "The relight ring fades out")
		_check(game.island.portal_pulses_done >= 1, "The portal pulse finishes (%d)" % game.island.portal_pulses_done)
		var settled := true
		for portal in game.island.portals:
			if float(portal.get_meta("open_pulse", -1.0)) >= 0.0:
				settled = false
		_check(settled, "No portal pulse is left running")
		Input.action_press("forward")
		await _frames(20)
		Input.action_release("forward")
		_check(explorer.active and explorer.global_position.distance_to(locked_start) > 0.25, "The child can walk again after the beat")

	# --- responsive prompt text stays short and device-prefixed ------------
	game._update_prompt()
	var prompt: String = str(hud.get("prompt_text"))
	_check(prompt.length() < 60, "Prompt text stays short after the pass (%s)" % prompt)

	print("Game feel smoke: %d failure(s)" % errors)
	quit(1 if errors > 0 else 0)


func _frames(n: int) -> void:
	for i in n:
		await process_frame
