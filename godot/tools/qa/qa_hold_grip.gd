extends "res://tools/qa/qa_base.gd"

## The direct test for "the tool floats in front of the hand": in every clip, at
## ten sampled frames, print the distance in metres from the hand bone origin to
## the prop's grip point, per tool. Fails if it is ever over 0.08 m.
##
## Run: qa.ps1 -Scenario tools/qa/qa_hold_grip.gd

const LIMIT := 0.08
const SAMPLES := 10
## clip name in the body player, and how the harness reaches it.
const CLIPS := ["idle", "run", "jump", "fall", "land", "glide", "grab", "pull_up", "interact"]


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
	var sk: Skeleton3D = ex.body_skeleton
	_check(ex.third_person, "third person is the default view")
	_check(sk != null and sk.find_bone("hand.R") >= 0, "the hand bone is there")
	_check(ex.held_blaster.visible, "a tool is in the hand")

	var worst := 0.0
	for tool: String in ["blaster", "whisk"]:
		ex.using_whisk = tool == "whisk"
		ex._apply_view()
		await _frames(4)
		var prop: Node3D = ex.held_whisk if tool == "whisk" else ex.held_blaster
		var grip: Vector3 = ex.GRIP_TABLE[tool][0]
		for clip: String in CLIPS:
			var clip_worst := 0.0
			for sample in SAMPLES:
				ex._play_clip_for_test(clip, float(sample) / float(SAMPLES))
				await _frames(1)
				var gap: float = (prop.global_transform * grip).distance_to(_hand_point(ex))
				clip_worst = maxf(clip_worst, gap)
			worst = maxf(worst, clip_worst)
			print("HOLD_GRIP tool=%s clip=%s worst=%.3f m" % [tool, clip, clip_worst])
			_check(clip_worst <= LIMIT, "%s in %s sits in the hand (%.3f m)" % [tool, clip, clip_worst])
	ex.using_whisk = false
	ex._apply_view()
	ex._back_to_state()
	await _frames(4)
	print("HOLD_GRIP worst_overall=%.3f m limit=%.2f" % [worst, LIMIT])
	_complete()


func _hand_point(ex) -> Vector3:
	var bone: int = ex.body_skeleton.find_bone("hand.R")
	return ex.body_skeleton.global_transform * ex.body_skeleton.get_bone_global_pose(bone).origin
