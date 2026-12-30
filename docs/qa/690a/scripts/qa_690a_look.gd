extends "res://tools/qa/qa_base.gd"

## Piece 690a: the 2-minute live look for the Grove push-roll stand.
## Windowed at STARLIGHT_QA_HOUR (green-noon | dusk), 1280x720, HUD hidden for
## the stills. The child (real W key, facing turned toward each waypoint) walks
## from the Grove spawn to the trail elbow, stops and looks at the stand, walks
## to the trough side, to behind the stone, pushes it to the ring, waits for
## the gate, walks round and into the nook, then stands and looks back until
## the 2-minute (120 s wall) mark. A still is saved at each stop into the out
## dir (arg after `--`): live-<hour>-NN-tag.png. Each look prints distance to
## the stand and the angle off the facing.
## This is a scripted adult run of the game on this machine, not a child.

const WAYPOINTS_SPAWN_ELBOW := Vector3(18.0, 0.0, 12.0)
const TROUGH_SIDE := Vector3(31.5, 0.0, 5.6)
const NOOK_APPROACH := Vector3(33.0, 0.0, -4.2)

var hour := "green-noon"
var stand = null
var t0 := 0
var shot := 0


func _scenario() -> void:
	hour = OS.get_environment("STARLIGHT_QA_HOUR")
	if hour.is_empty():
		hour = "green-noon"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		if is_instance_valid(game.cinematic) and game.cinematic.playing:
			game.cinematic.finish()
		game.hud.hide_menu()
		paused = false
		explorer.set_active(true)
		await _frames(2)
	game.hud.hide_menu()
	paused = false
	explorer.set_active(true)
	await _seconds(0.5)
	game._load_island("grove")
	await _seconds(0.4)
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "grove" and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	game.hud.hide_menu()
	paused = false
	explorer.set_active(true)
	game.island.hour.apply_hour(hour, false)
	await _seconds(0.5)
	stand = root.get_tree().get_first_node_in_group("roll_stands")
	_check(stand != null, "The Grove roll stand is in the world for the live look")
	if stand == null:
		_complete()
		return
	t0 = Time.get_ticks_msec()
	var spawn: Vector3 = explorer.global_position
	print("LOOK690 hour=%s spawn=(%.1f,%.1f,%.1f)" % [hour, spawn.x, spawn.y, spawn.z])
	# 0 s: at the spawn, facing the trail elbow.
	_face_point(WAYPOINTS_SPAWN_ELBOW)
	await _frames(20)
	await _snap_look("00-spawn")
	# Walk to the trail elbow (18, 12) with W, then stop and look at the stand.
	await _stroll_to(WAYPOINTS_SPAWN_ELBOW, 8.0)
	await _seconds(0.4)
	_look_at_point(stand.from_at.lerp(stand.ring_at, 0.5) + Vector3(0.0, 0.4, 0.0))
	await _frames(20)
	await _snap_look("01-trail-elbow")
	await _seconds(9.0)
	await _snap_look("02-trail-elbow-hold")
	# Walk from the elbow toward the trough side, stop and look at the stone.
	await _stroll_to(TROUGH_SIDE, 8.0)
	await _seconds(0.4)
	_look_at_point(stand.ball_pos() + Vector3(0.0, 0.2, 0.0))
	await _frames(20)
	await _snap_look("03-near-stone")
	await _seconds(9.0)
	await _snap_look("04-near-stone-hold")
	# Walk behind the stone on the trough line and look at it.
	var behind: Vector3 = stand.ball_pos() + Vector3(0.0, 0.0, 1.15)
	await _stroll_to(behind, 6.0)
	await _seconds(0.4)
	_face_point(stand.ball_pos())
	await _frames(16)
	await _snap_look("05-behind-stone")
	await _seconds(6.0)
	# Push to the ring with W, facing straight down the trough line (yaw from
	# the stand's own dir) so the stone stays on the line; snap at the lit frame.
	explorer.rotation.y = atan2(-float(stand.dir.x), -float(stand.dir.z))
	_key(KEY_W, true)
	var lit_at := -1
	var pushed_until := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < pushed_until:
		await physics_frame
		explorer.rotation.y = atan2(-float(stand.dir.x), -float(stand.dir.z))
		if bool(stand.lit):
			lit_at = Time.get_ticks_msec() - t0
			break
	await _snap_look("06-seat-lit")
	_key(KEY_W, false)
	var gate_until := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < gate_until and float(stand.gate_fraction()) < 0.999:
		await physics_frame
	await _seconds(0.3)
	await _snap_look("07-gate-open")
	await _seconds(4.0)
	await _snap_look("08-gate-open-hold")
	# Walk round the seated stone to the nook doorway and in.
	await _stroll_to(NOOK_APPROACH, 8.0)
	await _seconds(0.3)
	await _stroll_to(stand.nook_centre(), 6.0)
	await _seconds(0.3)
	_look_at_point(stand.nook_centre() + Vector3(0.0, 0.5, 0.0))
	await _frames(16)
	await _snap_look("09-in-nook")
	await _seconds(4.0)
	# Turn back toward the lit ring and the open doorway; stay for the rest of
	# the 2-minute look.
	_look_at_point(stand.ring_at + Vector3(0.0, 0.35, 0.0))
	await _frames(20)
	await _snap_look("10-nook-looking-out")
	var end_ms := t0 + 120000
	while Time.get_ticks_msec() < end_ms:
		await process_frame
	await _snap_look("11-two-minute-mark")
	print("LOOK690 hour=%s lit_at_ms=%d elapsed_ms=%d s=%.3f ring_distance=%.3f gate=%.2f" % [hour, lit_at, Time.get_ticks_msec() - t0, stand.s, stand.ring_distance(), stand.gate_fraction()])
	_complete()


func _face_point(target: Vector3) -> void:
	var to: Vector3 = target - explorer.global_position
	explorer.rotation.y = atan2(-to.x, -to.z)


func _look_at_point(point: Vector3) -> void:
	if explorer.third_person:
		_aim_shot_at(point)
		return
	var head: Vector3 = explorer.global_position + Vector3(0.0, 1.42, 0.0)
	var want: Vector3 = point - head
	explorer.rotation.y = atan2(-want.x, -want.z)
	explorer.look_pitch = clampf(atan2(want.y, Vector2(want.x, want.z).length()), -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)


func _stroll_to(target: Vector3, seconds: float) -> void:
	var until := Time.get_ticks_msec() + int(seconds * 1000.0)
	_key(KEY_W, true)
	while Time.get_ticks_msec() < until:
		await physics_frame
		var p: Vector3 = explorer.global_position
		if Vector2(p.x - target.x, p.z - target.z).length() < 0.35:
			break
		explorer.rotation.y = atan2(-(target.x - p.x), -(target.z - p.z))
	_key(KEY_W, false)
	await _seconds(0.3)


func _snap_look(tag: String) -> void:
	var p: Vector3 = explorer.global_position
	var to: Vector3 = stand.from_at.lerp(stand.ring_at, 0.5) - p
	var fwd := -explorer.global_transform.basis.z
	var off := rad_to_deg(acos(clampf(Vector3(fwd.x, 0.0, fwd.z).normalized().dot(Vector3(to.x, 0.0, to.z).normalized()), -1.0, 1.0)))
	var dist := Vector2(to.x, to.z).length()
	print("LOOK690 hour=%s t=%.1fs still=%s at=(%.1f,%.1f,%.1f) dist_to_stand=%.1f angle_to_stand=%.1f deg stand_gen=%.2f gate=%.2f lit=%s" % [
		hour, float(Time.get_ticks_msec() - t0) / 1000.0, tag, p.x, p.y, p.z, dist, off, float(stand.s), float(stand.gate_fraction()), str(stand.lit)])
	shot += 1
	var png := out_dir.path_join("live-%s-%s.png" % [hour, tag])
	if DisplayServer.get_name() == "headless":
		return
	for i in 6:
		game.hud.visible = false
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(png)
	_check(result == OK, "Saved %s.png" % png.get_file())
