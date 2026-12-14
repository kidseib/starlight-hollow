extends "res://tools/qa/qa_base.gd"

## 288: the puff lift measured in a windowed, traced run. 287 never traced it:
## the stills run reported lifts=0, and the cost probe was headless script time.
##
## Four numbers, each from the game itself:
##   1. the plain jump's own apex and air time,
##   2. the peak with one puff at the apex, above the start and above that apex,
##   3. whether a second puff in the same air time moves her at all,
##   4. the frame cost of the frame the lift lands on.
##
##   qa.ps1 -Out build/qa/288/lift -Scenario tools/qa/qa_288_lift.gd

var frame_us: Array[float] = []
var process_ms: Array[float] = []


func _sample() -> float:
	var now := Time.get_ticks_usec()
	var last: float = 0.0 if frame_us.is_empty() else float(frame_us[-1])
	frame_us.append(float(now - (last + 1) if false else now))
	process_ms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	return float(now)


## One jump, no puff. The child stands still on flat ground first, so nothing but
## the jump moves her.
func _jump_alone(tag: String) -> Dictionary:
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	explorer.look_pitch = 0.0
	await _frames(6)
	_ensure_playing()
	# No teleport: the child boots on the Meadow's own ground, and a jump is only
	# read where the game says she is standing. Wait for the floor, bounded.
	for i in 60:
		if explorer.is_on_floor():
			break
		await physics_frame
	var start_y: float = explorer.global_position.y
	var peak := start_y
	var peak_at := 0
	var frames := 0
	print("LIFT288 tag=%s gate active=%s paused=%s floor=%s at=%s" % [tag, str(explorer.active), str(paused), str(explorer.is_on_floor()), str(explorer.global_position.round())])
	await _jump()
	var left_ground := false
	for i in 150:
		await physics_frame
		frames += 1
		var y: float = explorer.global_position.y
		if y > peak + 0.0005:
			peak = y
			peak_at = frames
		if not explorer.is_on_floor():
			left_ground = true
		elif left_ground:
			break
	var air_s := float(frames) / float(Engine.physics_ticks_per_second)
	print("LIFT288 tag=%s start_y=%.3f apex=%.3f rise=%.3f frames=%d air_s=%.2f" % [tag, start_y, peak, peak - start_y, peak_at, air_s])
	return {"start": start_y, "peak": peak, "rise": peak - start_y, "air_s": air_s, "frames": frames}


## A jump, one puff at the apex, then a second puff a few frames later. Everything
## is read from the game: the lift counter, the velocity the lift wrote, and the
## frames on either side of it.
func _jump_and_puff(tag: String) -> Dictionary:
	explorer.global_position = Vector3(0.0, float(game.island._ground_at(0.0, 30.0)) + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = 0.0
	_ensure_playing()
	for i in 60:
		if explorer.is_on_floor():
			break
		await physics_frame
	var start_y: float = explorer.global_position.y
	var lifts_before: int = explorer.puff_lifts
	print("LIFT288 tag=%s gate active=%s paused=%s floor=%s at=%s" % [tag, str(explorer.active), str(paused), str(explorer.is_on_floor()), str(explorer.global_position.round())])
	var peak := start_y
	var apex_v := 0.0
	var lifted_v := 0.0
	var lift_frame := -1
	var worst_frame_us := 0.0
	var worst_frame_at := -1
	var peak_frame := 0
	var frames := 0
	var second_v := 0.0
	var second_lifts := 0
	var second_peak_before := 0.0
	await _jump()
	var left_ground := false
	var puffed := false
	var puffed_twice := false
	var last_us := Time.get_ticks_usec()
	for i in 170:
		await physics_frame
		var now := Time.get_ticks_usec()
		var gap_us := float(now - last_us)
		last_us = now
		frames += 1
		frame_us.append(gap_us)
		process_ms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		# The lift goes in at the apex: the frame where her rise stops, within
		# 0.35 m/s, which is the game's own APEX_WINDOW scale.
		if not puffed and not explorer.is_on_floor() and absf(explorer.velocity.y) <= 0.35:
			puffed = true
			apex_v = explorer.velocity.y
			peak = maxf(peak, explorer.global_position.y)
			explorer.pending_puff = true
			await physics_frame
			lifted_v = explorer.velocity.y
			lift_frame = frames
			worst_frame_us = maxf(worst_frame_us, float(Time.get_ticks_usec() - now))
			worst_frame_at = frames
			continue
		if puffed and not puffed_twice and frames >= lift_frame + 6:
			puffed_twice = true
			second_v = explorer.velocity.y
			second_peak_before = explorer.global_position.y
			explorer.pending_puff = true
			await physics_frame
			second_lifts = explorer.puff_lifts - lifts_before
			print("LIFT288 tag=%s second_puff v_before=%.3f v_after=%.3f lifts=%d (one air time)" % [
				tag, second_v, explorer.velocity.y, second_lifts,
			])
			continue
		var y: float = explorer.global_position.y
		if y > peak + 0.0005:
			peak = y
			peak_frame = frames
		if not explorer.is_on_floor():
			left_ground = true
		elif left_ground:
			break
	var lifts: int = explorer.puff_lifts - lifts_before
	var worst := 0.0
	var mean := 0.0
	for v in frame_us:
		worst = maxf(worst, v)
		mean += v
	mean /= maxf(1.0, float(frame_us.size()))
	print("LIFT288 tag=%s start_y=%.3f peak=%.3f rise=%.3f apex_v=%.3f lift_v=%.3f lift_frame=%d peak_frame=%d lifts=%d frames=%d air_s=%.2f" % [
		tag, start_y, peak, peak - start_y, apex_v, lifted_v, lift_frame, peak_frame, lifts, frames, float(frames) / float(Engine.physics_ticks_per_second),
	])
	print("LIFT288 tag=%s frame_cost frames=%d mean_us=%.0f worst_us=%.0f worst_at=%d worst_process_ms=%.1f" % [
		tag, frame_us.size(), mean, worst, worst_frame_at, process_ms[-1],
	])
	return {"start": start_y, "peak": peak, "rise": peak - start_y, "lifts": lifts, "frames": frames, "worst_us": worst, "mean_us": mean}


func _scenario() -> void:
	while not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
	await _seconds(0.8)
	explorer.third_person = true
	var plain := await _jump_alone("plain")
	var lifted := await _jump_and_puff("puff")
	# Both jump from a different ground height, so the comparison is each run's own
	# rise above its own start, never the two peak heights against each other.
	var above_apex: float = float(lifted.rise) - float(plain.rise)
	print("LIFT288 summary plain_rise=%.3f puff_rise=%.3f above_jump_apex=%.3f plain_air_s=%.2f puff_air_s=%.2f" % [
		float(plain.rise), float(lifted.rise), above_apex, float(plain.air_s), float(lifted.frames) / float(Engine.physics_ticks_per_second),
	])
	# The rule, read from the game rather than restated: the lift is allowed only
	# in the air, once, and never on the sail.
	_check(Explorer.puff_lift_allowed(true, false, false), "the lift is allowed in the air, once, off the sail")
	_check(not Explorer.puff_lift_allowed(true, true, false), "a second puff in one air time is refused")
	_check(not Explorer.puff_lift_allowed(false, false, false), "the lift is refused on the ground")
	_check(not Explorer.puff_lift_allowed(true, false, true), "the lift is refused on the sail")
	_check(int(lifted.lifts) == 1, "one jump buys exactly one lift (%d)" % int(lifted.lifts))
	_check(above_apex > 1.25 and above_apex < 2.00, "the lift tops the jump's own apex by %.2f m" % above_apex)
	_check(float(lifted.rise) > 3.19, "a jump and a puff reach %.2f m, above the 3.19 m Falls shelf top" % float(lifted.rise))
	_check(float(lifted.rise) > float(plain.rise), "the puff reaches higher than the jump (%.2f m against %.2f m)" % [float(lifted.rise), float(plain.rise)])
