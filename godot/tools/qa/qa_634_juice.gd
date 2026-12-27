extends "res://tools/qa/qa_base.gd"

## Piece 634: before/after evidence for the three loop-juice moments.
## Run windowed (D3D12) with an output dir and a tag:
##   ... --script res://tools/qa/qa_634_juice.gd -- <out-dir> --tag=before|after
## 1. Stills at 1920x1050: aimed pickup before take, take+3 frames, counter
##    (0.5 s later), milestone (5th take), hit (`_on_zap` +2 frames).
## 2. Frame time at the three places of the 632 perf record (bridge, market,
##    cove): idle 40 frames, three pickups 0.38 s apart, five `_on_zap` hits,
##    one milestone take. Prints J634_PERF lines (mean/p95/max ms, over 22.2 ms,
##    event frames) and J634_DOUBLE for a same-frame double pickup.

const BUDGET_MS := 1000.0 / 45.0
const PLACES := [
	["bridge", "meadow", Vector3(-13.0, -1.36, 7.5)],
	["market", "meadow", Vector3(6.95, 0.0, 1.35)],
	["cove", "cove", Vector3.ZERO],
]

var tag := "run"


func _wait_ready() -> void:
	_skip_cinematic()
	for i in 2400:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		if not is_instance_valid(explorer) or (not explorer.active and not veil_up):
			_ensure_playing()
		await process_frame
	_ensure_playing()
	await _seconds(0.5)


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var png := out_dir.path_join(name + ".png")
	var res := img.save_png(png)
	print("J634_STILL %s %dx%d save=%d tally=%d bump=%.2f flights=%d milestone=%s" % [
		name, img.get_width(), img.get_height(), res,
		int(game.hud.get("pickup_tally")), float(game.hud.get("tally_bump")),
		(game.hud.get("star_flights") as Array).size(), str(game.hud.get("milestone_text")),
	])
	_check(res == OK, "still saved %s" % name)


func _stats(place: String, kind: String, frames: Array[float], events: Array[int]) -> void:
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for f in frames:
		total += f
		if f * 1000.0 > BUDGET_MS:
			over += 1
	var n := frames.size()
	var mean := total / maxf(float(n), 1.0)
	var p95: float = sorted[int(round(0.95 * float(n - 1)))] if n > 0 else 0.0
	var mx: float = sorted[n - 1] if n > 0 else 0.0
	var ev := []
	for i in events:
		if i >= 0 and i < n:
			ev.append("%d:%.2f" % [i, frames[i] * 1000.0])
	print("J634_PERF place=%s kind=%s frames=%d mean_ms=%.2f p95_ms=%.2f max_ms=%.2f over22=%d ev=[%s]" % [
		place, kind, n, mean * 1000.0, p95 * 1000.0, mx * 1000.0, over, ", ".join(ev),
	])


func _fresh_pickups(fun: Node, count: int) -> Array:
	var out := []
	for item: Dictionary in fun.pickups:
		if not item.taken and is_instance_valid(item.node):
			out.append(item)
			if out.size() >= count:
				break
	return out


func _sample(fun: Node, seconds: float, takes: Array, hits: Array) -> Array:
	var frames: Array[float] = []
	var events: Array[int] = []
	var last := Time.get_ticks_usec()
	var start := last
	var ti := 0
	var hi := 0
	while float(Time.get_ticks_usec() - start) / 1000000.0 < seconds:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
		var elapsed := float(now - start) / 1000000.0
		if ti < takes.size() and elapsed >= float(ti) * 0.38 + 0.05:
			events.append(frames.size() - 1)
			fun._take_pickup(int(takes[ti]))
			ti += 1
		if hi < hits.size() and elapsed >= float(hi) * 0.15 + 0.05:
			events.append(frames.size() - 1)
			fun._on_zap()
			hi += 1
	return [frames, events]


func _run_place(place: String, anchor: Vector3, stills: bool) -> void:
	var island = game.island
	var fun = island.fun_pass
	if fun == null:
		_check(false, "%s has a fun layer" % place)
		return
	# Nearest untaken pickup to the place anchor.
	var best: Dictionary = {}
	var best_d := 1.0e9
	for item: Dictionary in fun.pickups:
		if item.taken or not is_instance_valid(item.node):
			continue
		var at: Vector3 = item.node.global_position
		var d := Vector2(at.x - anchor.x, at.z - anchor.z).length()
		if d < best_d:
			best_d = d
			best = item
	if best.is_empty():
		_check(false, "%s has an untaken pickup" % place)
		return
	var target: Node3D = best.node
	var dir := Vector3(1.0, 0.0, 1.0).normalized()
	var stand: Vector3 = target.global_position + dir * 2.6
	stand.y = island._ground_at(stand.x, stand.z) + 0.08
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _frames(18)
	if stills:
		_aim_at(target.global_position + Vector3.UP * 0.05)
		await _frames(10)
		await _shot(tag + "-" + place + "-pickup-before")
		var idx: int = fun.pickups.find(best)
		fun._take_pickup(idx)
		await _frames(3)
		print("J634_TAKE place=%s taken=%d streak=%d sound_plays=%d flights=%d flash_visible=%d" % [
			place, fun.taken_count, fun.streak, fun.sound_plays,
			(game.hud.get("star_flights") as Array).size(), _flash_visible(fun),
		])
		await _shot(tag + "-" + place + "-pickup-take")
		await _seconds(0.5)
		await _shot(tag + "-" + place + "-pickup-counter")
		# Take further pickups quickly until the 5th of this visit (milestone).
		var guard := 0
		while fun.taken_count % 5 != 0 and guard < 12:
			var more := _fresh_pickups(fun, 1)
			if more.is_empty():
				break
			fun._take_pickup(fun.pickups.find(more[0]))
			await _frames(2)
			guard += 1
		await _frames(3)
		print("J634_MILESTONE place=%s taken=%d milestone_text=%s text=%s" % [
			place, fun.taken_count, str(game.hud.get("milestone_text")), str(game.hud.get("streak_text")),
		])
		await _shot(tag + "-" + place + "-milestone")
		await _seconds(1.0)
		fun._on_zap()
		await _frames(2)
		await _shot(tag + "-" + place + "-hit")
		await _seconds(0.8)
	# ---- frame cost ----
	await _sample(fun, 0.9, [], [])  # erase the stills' settle
	var idle: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 40:
		await process_frame
		var now := Time.get_ticks_usec()
		idle.append(float(now - last) / 1000000.0)
		last = now
	_stats(place, "idle", idle, [])
	var take_ids := []
	for it: Dictionary in _fresh_pickups(fun, 3):
		take_ids.append(fun.pickups.find(it))
	if take_ids.size() < 3:
		_check(false, "%s has three fresh pickups for the take sample" % place)
	else:
		var r: Array = await _sample(fun, 2.2, take_ids, [])
		_stats(place, "take", r[0], r[1])
	await _seconds(0.4)
	var rh: Array = await _sample(fun, 1.2, [], [0, 1, 2, 3, 4])
	_stats(place, "hit", rh[0], rh[1])
	await _seconds(0.4)
	var fifth := _fresh_pickups(fun, 1)
	if not fifth.is_empty():
		var guard := 0
		while fun.taken_count % 5 != 4 and guard < 12:
			var more := _fresh_pickups(fun, 1)
			if more.is_empty():
				break
			fun._take_pickup(fun.pickups.find(more[0]))
			await _frames(2)
			guard += 1
		fifth = _fresh_pickups(fun, 1)
		var rm: Array = await _sample(fun, 1.0, [fun.pickups.find(fifth[0])], [])
		_stats(place, "milestone", rm[0], rm[1])
		print("J634_MILESTONE_PERF place=%s taken=%d milestone_text=%s" % [place, fun.taken_count, str(game.hud.get("milestone_text"))])


func _flash_visible(fun: Node) -> int:
	var n := 0
	for s in fun._flash_slots:
		if is_instance_valid(s) and s.visible:
			n += 1
	return n


## 634: Cove has no FunPass layer (it exists in meadow, grove and words only),
## so the third place measures the HUD and sound side of the same effects:
## three `prize_flight` calls 0.38 s apart plus `sound.effect("pickup")` and
## `sound.effect("milestone")`.
func _run_cove() -> void:
	await _sample_hud(1.5)
	var idle: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 40:
		await process_frame
		var now := Time.get_ticks_usec()
		idle.append(float(now - last) / 1000000.0)
		last = now
	_stats("cove", "idle", idle, [])
	var frames: Array[float] = []
	var events: Array[int] = []
	var snd: Node = game.sound
	last = Time.get_ticks_usec()
	var start := last
	var step := 0
	while float(Time.get_ticks_usec() - start) / 1000000.0 < 2.2:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
		var elapsed := float(now - start) / 1000000.0
		if step < 3 and elapsed >= float(step) * 0.38 + 0.05:
			events.append(frames.size() - 1)
			var cam_pos: Vector3 = explorer.camera.global_position - explorer.camera.global_transform.basis.z * 2.2
			game.hud.prize_flight(cam_pos, false, 1, 1)
			if is_instance_valid(snd) and snd.has_method("effect"):
				snd.effect("pickup")
			step += 1
	_stats("cove", "take_hud_audio", frames, events)
	await _seconds(0.5)
	var fm: Array[float] = []
	var evm: Array[int] = []
	last = Time.get_ticks_usec()
	start = last
	var pulsed := false
	while float(Time.get_ticks_usec() - start) / 1000000.0 < 1.2:
		await process_frame
		var now := Time.get_ticks_usec()
		fm.append(float(now - last) / 1000000.0)
		last = now
		if not pulsed and float(now - start) / 1000000.0 >= 0.05:
			pulsed = true
			evm.append(fm.size() - 1)
			if game.hud.has_method("pickup_milestone"):
				game.hud.pickup_milestone(5)
			if is_instance_valid(snd) and snd.has_method("effect"):
				snd.effect("milestone")
	_stats("cove", "milestone_hud_audio", fm, evm)
	if tag == "after":
		await _shot(tag + "-cove-hud-milestone")


func _sample_hud(seconds: float) -> void:
	var last := Time.get_ticks_usec()
	var start := last
	while float(Time.get_ticks_usec() - start) / 1000000.0 < seconds:
		await process_frame


func _scenario() -> void:
	root.size = Vector2i(1920, 1050)
	var args := OS.get_cmdline_user_args()
	var cove_only := false
	for a in args:
		if a.begins_with("--tag="):
			tag = a.substr(6)
		if a == "--cove-only":
			cove_only = true
	await _wait_ready()
	print("J634_SETUP tag=%s window=%dx%d quality=%s adapter=%s" % [
		tag, root.size.x, root.size.y, str(game.hud.get("quality")), RenderingServer.get_video_adapter_name(),
	])
	if cove_only:
		await _goto_cove()
		await _run_cove()
		_complete()
		return
	# ---- stills at market (and a cove pickup too) ----
	await _run_place("market", Vector3(6.95, 0.0, 1.35), true)
	# Double pickup on the same frame (stacking guard).
	var fun = game.island.fun_pass
	var two := _fresh_pickups(fun, 2)
	if two.size() == 2:
		var before_taken: int = fun.taken_count
		var before_snd: int = fun.sound_plays
		fun._take_pickup(fun.pickups.find(two[0]))
		fun._take_pickup(fun.pickups.find(two[1]))
		await _frames(2)
		var flash_n := _flash_visible(fun)
		var flights: int = (game.hud.get("star_flights") as Array).size()
		var snd_n: int = fun.sound_plays - before_snd
		print("J634_DOUBLE taken=%d sound_plays=%d flash_visible=%d flights=%d burst_emitting=%s" % [
			fun.taken_count - before_taken, snd_n, flash_n, flights, str(fun.burst.emitting),
		])
		_check(fun.taken_count - before_taken == 2, "a same-frame double pickup takes both (%d)" % (fun.taken_count - before_taken))
		_check(flash_n <= 2 and flights <= 8, "a same-frame double pickup stays bounded (flash %d, flights %d)" % [flash_n, flights])
		await _seconds(0.8)
	# ---- per-place frame cost: bridge (meadow), then cove ----
	await _run_place("bridge", Vector3(-13.0, -1.36, 7.5), false)
	# Travel to Cove for the third place.
	await _goto_cove()
	await _run_cove()
	_complete()


func _goto_cove() -> void:
	game.progress.zone = "cove"
	game.progress.write()
	game._travel("cove")
	for i in 900:
		await _frames(1)
		if is_instance_valid(game.island) and game.island.id == "cove" and not game.travel_queued:
			break
	await _seconds(0.8)
	_ensure_playing()
	await _frames(8)
	if is_instance_valid(game.island) and game.island.has_method("await_scene_settled"):
		await game.island.await_scene_settled()
	await _seconds(1.0)
