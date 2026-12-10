# Branch-only probe for iteration 150: loads the animated player glb and
# measures every clip. It reports length and frame count, the biggest pose
# difference between the first and last frame of each loop, and how far each
# one-shot starts and ends from the neutral pose. It also proves the grab clip
# ends exactly where the pull_up clip starts.
#
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
#     --script res://tools/qa/qa_player_anim.gd
extends SceneTree

const MODEL := "res://assets/models/player.glb"
const FPS := 30.0
const LOOPS := ["idle", "run", "fall", "glide"]
const ONE_SHOTS := ["jump_up", "land", "interact"]
# length in seconds, frames at 30 fps
const EXPECT := {
	"idle": [3.000, 90],
	"run": [0.400, 12],
	"jump_up": [0.500, 15],
	"fall": [0.600, 18],
	"land": [0.367, 11],
	"glide": [0.800, 24],
	"grab": [0.267, 8],
	"pull_up": [0.433, 13],
	"interact": [0.467, 14],
}

var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, text: String) -> void:
	checks += 1
	print(("PASS: " if ok else "FAIL: ") + text)
	if not ok:
		failures += 1


func _read(skeleton: Skeleton3D) -> Array:
	var shots := []
	for i in skeleton.get_bone_count():
		shots.append(skeleton.get_bone_pose_rotation(i))
		shots.append(skeleton.get_bone_pose_position(i))
	return shots


func _bone_point(player: AnimationPlayer, skeleton: Skeleton3D, clip: String, bone: int, t: float) -> Vector3:
	player.play(clip)
	player.seek(clampf(t, 0.0, player.get_animation(clip).length), true)
	player.advance(0.0)
	return skeleton.get_bone_global_pose(bone).origin


## The ball of the boot: 0.10 m along the foot bone from the ankle (the bone is
## 0.166 m long, so this is the same point the build plants on the ground).
func _ball_point(player: AnimationPlayer, skeleton: Skeleton3D, clip: String, bone: int, t: float) -> Vector3:
	player.play(clip)
	player.seek(clampf(t, 0.0, player.get_animation(clip).length), true)
	player.advance(0.0)
	var pose := skeleton.get_bone_global_pose(bone)
	return pose.origin + pose.basis.y.normalized() * 0.10


func _sample(player: AnimationPlayer, skeleton: Skeleton3D, clip: String, t: float) -> Array:
	player.play(clip)
	player.seek(clampf(t, 0.0, player.get_animation(clip).length), true)
	# advance(0) applies the seeked state without letting the clip run on. Reading
	# after a process frame would sample 1/60 s into the clip and fake a pop.
	player.advance(0.0)
	return _read(skeleton)


## Biggest rotation (degrees) and position (metres) difference over all bones.
func _delta(first: Array, second: Array, skeleton: Skeleton3D = null) -> Vector2:
	var rot := 0.0
	var pos := 0.0
	var rot_bone := ""
	var pos_bone := ""
	for i in range(0, first.size(), 2):
		var angle := rad_to_deg((first[i] as Quaternion).angle_to(second[i] as Quaternion))
		if angle > rot:
			rot = angle
			if skeleton != null:
				rot_bone = skeleton.get_bone_name(i / 2)
	for i in range(1, first.size(), 2):
		var gap := ((first[i] as Vector3) - (second[i] as Vector3)).length()
		if gap > pos:
			pos = gap
			if skeleton != null:
				pos_bone = skeleton.get_bone_name((i - 1) / 2)
	if skeleton != null and rot > 1.0:
		print("  worst rotation bone=%s %.2f deg" % [rot_bone, rot])
	if skeleton != null and pos > 0.001:
		print("  worst position bone=%s %.4f m" % [pos_bone, pos])
	return Vector2(rot, pos)


func _run() -> void:
	print("ANIM probe start fps=%.0f" % FPS)
	var packed := load(MODEL) as PackedScene
	_check(packed != null, "the glb loads")
	if packed == null:
		_finish()
		return
	var model := packed.instantiate()
	root.add_child(model)
	await process_frame

	var player: AnimationPlayer = null
	var skeleton: Skeleton3D = null
	for node: Node in model.find_children("*", "AnimationPlayer", true, false):
		player = node as AnimationPlayer
		break
	for node: Node in model.find_children("*", "Skeleton3D", true, false):
		skeleton = node as Skeleton3D
		break
	_check(player != null, "the glb carries an AnimationPlayer")
	_check(skeleton != null and skeleton.get_bone_count() == 20, "the glb carries the 20-bone rig")
	if player == null or skeleton == null:
		_finish()
		return

	var names := player.get_animation_list()
	print("CLIPS %s" % ", ".join(names))
	_check(names.size() == EXPECT.size(), "the glb has %d clips (found %d)" % [EXPECT.size(), names.size()])

	var neutral := _read(skeleton)
	var neutral_rot := 0.0
	var neutral_pos := 0.0
	for i in range(0, neutral.size(), 2):
		neutral_rot = maxf(neutral_rot, rad_to_deg((neutral[i] as Quaternion).angle_to(Quaternion())))
	for i in range(1, neutral.size(), 2):
		neutral_pos = maxf(neutral_pos, (neutral[i] as Vector3).length())
	print("NEUTRAL rest sample dq=%.4f deg dp=%.6f m" % [neutral_rot, neutral_pos])

	var loop_worst := Vector2.ZERO
	var shot_worst := Vector2.ZERO
	var samples := {}
	for clip: String in EXPECT:
		_check(clip in names, "clip %s exists" % clip)
		if not clip in names:
			continue
		var anim := player.get_animation(clip)
		var frames := roundi(anim.length * FPS)
		print("CLIP %-8s length=%.3f frames=%d tracks=%d" % [clip, anim.length, frames, anim.get_track_count()])
		_check(absf(anim.length - float(EXPECT[clip][0])) <= 0.011, "%s length is %.3f s" % [clip, anim.length])
		_check(frames == int(EXPECT[clip][1]), "%s has %d frames at 30 fps" % [clip, frames])

		var first := _sample(player, skeleton, clip, 0.0)
		var last := _sample(player, skeleton, clip, anim.length)
		if clip in LOOPS:
			var raw := 0.0
			for i in anim.get_track_count():
				var count := anim.track_get_key_count(i)
				if anim.track_get_type(i) == Animation.TYPE_ROTATION_3D:
					raw = maxf(raw, rad_to_deg((anim.track_get_key_value(i, 0) as Quaternion).angle_to(
						anim.track_get_key_value(i, count - 1) as Quaternion)))
			print("  raw first->last key dq=%.4f deg" % raw)
		samples[clip] = [first, last]
		if clip in LOOPS:
			var closed := _delta(first, last)
			loop_worst = loop_worst.max(closed)
			print("LOOP %-8s dq=%.4f deg dp=%.6f m" % [clip, closed.x, closed.y])
			_check(closed.x < 0.1 and closed.y < 0.00001, "%s loops closed" % clip)
		else:
			var start := _delta(first, neutral)
			var stop := _delta(last, neutral)
			shot_worst = shot_worst.max(start).max(stop)
			print("SHOT %-8s start dq=%.4f dp=%.6f  end dq=%.4f dp=%.6f" % [clip, start.x, start.y, stop.x, stop.y])

	for clip: String in ONE_SHOTS:
		if not clip in samples:
			continue
		var start := _delta(samples[clip][0], neutral, skeleton)
		var stop := _delta(samples[clip][1], neutral, skeleton)
		_check(start.x < 0.1 and start.y < 0.00001, "%s starts at neutral" % clip)
		_check(stop.x < 0.1 and stop.y < 0.00001, "%s ends at neutral" % clip)

	if "grab" in samples and "pull_up" in samples:
		var chain := _delta(samples["grab"][1], samples["pull_up"][0])
		print("CHAIN grab.end -> pull_up.start dq=%.4f deg dp=%.6f m" % [chain.x, chain.y])
		_check(chain.x < 0.01 and chain.y < 0.00001, "grab hands off to pull_up without a pop")
		var grab_start := _delta(samples["grab"][0], neutral)
		var pull_end := _delta(samples["pull_up"][1], neutral)
		print("CHAIN neutral -> grab.start dq=%.4f deg | pull_up.end -> neutral dq=%.4f deg" % [
			grab_start.x, pull_end.x])
		_check(grab_start.x < 0.01 and pull_end.x < 0.01, "the grab/pull_up chain opens and closes at neutral")

	# The ball of the boot must move backwards at the game's 6.8 m/s, or the run
	# skates. The ankle is slower than the ground because the heel rolls up.
	var foot := skeleton.find_bone("foot.L")
	_check(foot >= 0, "the foot.L bone exists")
	if foot >= 0 and "run" in names:
		var ball_speeds := []
		var ankle_speeds := []
		var ball_before := _ball_point(player, skeleton, "run", foot, 0.0)
		var ankle_before := _bone_point(player, skeleton, "run", foot, 0.0)
		for step in [1, 2]:
			var ball_after := _ball_point(player, skeleton, "run", foot, step / FPS)
			var ankle_after := _bone_point(player, skeleton, "run", foot, step / FPS)
			ball_speeds.append(Vector2(ball_after.x - ball_before.x, ball_after.z - ball_before.z).length() * FPS)
			ankle_speeds.append(Vector2(ankle_after.x - ankle_before.x, ankle_after.z - ankle_before.z).length() * FPS)
			ball_before = ball_after
			ankle_before = ankle_after
		print("SLIDE run stance ball=%.3f, %.3f m/s | ankle=%.3f, %.3f m/s (game 6.8)" % [
			ball_speeds[0], ball_speeds[1], ankle_speeds[0], ankle_speeds[1]])
		for speed: float in ball_speeds:
			_check(absf(speed - 6.8) < 0.06, "the ball of the boot travels at 6.8 m/s (%.2f)" % speed)

	# Bone coverage: every track should name one of the 20 bones.
	var bones_hit := {}
	for clip: String in EXPECT:
		if not clip in names:
			continue
		var anim := player.get_animation(clip)
		for i in anim.get_track_count():
			var path := anim.track_get_path(i)
			bones_hit[path.get_concatenated_subnames()] = true
	var missing := []
	for i in skeleton.get_bone_count():
		if not bones_hit.has(skeleton.get_bone_name(i)):
			missing.append(skeleton.get_bone_name(i))
	print("BONES animated=%d of 20 missing=%s" % [bones_hit.size(), str(missing)])
	_check(bones_hit.size() >= 19, "at least 19 of 20 bones carry animation")
	print("ANIM worst loop dq=%.4f deg dp=%.6f m | worst one-shot neutral dq=%.4f deg dp=%.6f m" % [
		loop_worst.x, loop_worst.y, shot_worst.x, shot_worst.y])
	_finish()


func _finish() -> void:
	print("ANIM %d check(s), %d failure(s)" % [checks, failures])
	quit(1 if failures else 0)
