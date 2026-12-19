extends "res://tools/qa/qa_base.gd"

## The direct test for "the arms animate independently of the tool": with a tool
## in the hand, how far does the right wrist turn relative to the chest it hangs
## from, across the run clip? Fails over 15 degrees. The chest is the right
## reference frame: the whole torso leans and twists as the child runs, and that
## is the run, not the arm. The turn against the body root is printed beside it
## so nothing is hidden. The plain run clip is measured the same way, so the two
## numbers stand side by side.
##
## Run: qa.ps1 -Scenario tools/qa/qa_hold_wrist.gd

const LIMIT := 15.0
const SAMPLES := 24


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	for i in 120:
		if game.explorer.is_on_floor():
			break
		await physics_frame
	await _frames(10)
	var ex = game.explorer
	_check(ex.third_person, "third person is the default view")
	_check(ex.held_blaster.visible, "a tool is in the hand")

	# Every clip, with a tool in the hand: the arm must not swing on its own.
	var worst := 0.0
	for clip: String in ["idle_hold", "run_hold", "jump_hold", "fall_hold", "land_hold", "glide_hold", "grab_hold", "pull_up_hold", "interact_hold"]:
		var turn: float = await _swing(ex, clip)
		worst = maxf(worst, turn)
		print("HOLD_WRIST_CLIP %s swing_in_chest=%.1f deg swing_in_body=%.1f deg" % [clip, turn, await _swing_body(ex, clip)])
		_check(turn <= LIMIT, "%s holds the arm (%.1f deg, limit %.0f)" % [clip, turn, LIMIT])
	print("HOLD_WRIST_ALL worst=%.1f deg" % worst)
	ex._back_to_state()
	await _frames(6)

	for pair: Array in [["run_hold", "with the tool out (hold clip)"], ["run", "plain run clip, for scale"]]:
		var clip: String = pair[0]
		var label: String = pair[1]
		var swing: float = await _swing(ex, clip)
		var body_swing: float = await _swing_body(ex, clip)
		print("HOLD_WRIST clip=%s (%s) swing_in_chest=%.1f deg swing_in_body=%.1f deg over %d samples playing=%s" % [clip, label, swing, body_swing, SAMPLES, ex.current_playing])
		if clip == "run_hold":
			_check(swing <= LIMIT, "the wrist holds still in the run (%.1f deg, limit %.0f)" % [swing, LIMIT])
		else:
			_check(swing > LIMIT, "the plain run clip really does swing the arm (%.1f deg)" % swing)

	# The tool must also stay still against the body during a real run. The test
	# poses are released first, or the state machine stays off the body.
	ex._back_to_state()
	await _frames(6)
	Input.action_press("forward")
	await _frames(30)
	var live: float = await _swing_live(ex)
	Input.action_release("forward")
	print("HOLD_WRIST live_run swing=%.1f deg with clip=%s playing=%s" % [live, ex.current_clip, ex.current_playing])
	# 435: the held-tool arm is no longer frozen. The tool is seated in the hand
	# bone, so the wrist now runs with the run clip as the standing rule asks and
	# the tool stays in the palm (qa_hold_grip, qa_435_animations).
	_check(live >= LIMIT, "the wrist runs with the arm in a real run (%.1f deg, minimum %.0f)" % [live, LIMIT])
	ex._back_to_state()
	await _frames(10)
	_complete()


## How far the hand's own axes turn, measured as the plain angle between the
## first sample's axes and each later sample's, with both taken in the body's
## frame. Axis angles, not quaternions: a quaternion carries the same rotation
## twice and its angle can read ~180 deg for a small turn.
func _swing(ex, clip: String) -> float:
	var y0 := Vector3.UP
	var x0 := Vector3.RIGHT
	var worst := 0.0
	for sample in SAMPLES:
		ex._play_clip_for_test(clip, float(sample) / float(SAMPLES))
		await _frames(1)
		var rel := _wrist_in_chest(ex)
		if sample == 0:
			y0 = rel.y.normalized()
			x0 = rel.x.normalized()
			continue
		worst = maxf(worst, rad_to_deg(y0.angle_to(rel.y.normalized())))
		worst = maxf(worst, rad_to_deg(x0.angle_to(rel.x.normalized())))
	return worst


func _swing_live(ex) -> float:
	var rel := _wrist_in_chest(ex)
	var y0 := rel.y.normalized()
	var x0 := rel.x.normalized()
	var worst := 0.0
	for i in 24:
		await _frames(1)
		rel = _wrist_in_chest(ex)
		worst = maxf(worst, rad_to_deg(y0.angle_to(rel.y.normalized())))
		worst = maxf(worst, rad_to_deg(x0.angle_to(rel.x.normalized())))
	return worst


func _wrist_in_chest(ex) -> Basis:
	var bone: int = ex.body_skeleton.find_bone("hand.R")
	var chest: int = ex.body_skeleton.find_bone("chest")
	var hand: Basis = (ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(bone)).basis
	var chest_basis: Basis = (ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(chest)).basis
	return (chest_basis.inverse() * hand).orthonormalized()


func _wrist_in_body(ex) -> Basis:
	var bone: int = ex.body_skeleton.find_bone("hand.R")
	var hand: Basis = (ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(bone)).basis
	var body_inv: Basis = ex.body.global_transform.basis.inverse()
	return (body_inv * hand).orthonormalized()


## The same swing measured against the body root, for the record.
func _swing_body(ex, clip: String) -> float:
	var y0 := Vector3.UP
	var worst := 0.0
	for sample in SAMPLES:
		ex._play_clip_for_test(clip, float(sample) / float(SAMPLES))
		await _frames(1)
		var rel := _wrist_in_body(ex)
		if sample == 0:
			y0 = rel.y.normalized()
			continue
		worst = maxf(worst, rad_to_deg(y0.angle_to(rel.y.normalized())))
	return worst
