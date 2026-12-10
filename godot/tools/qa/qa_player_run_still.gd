# Branch-only staging probe for iteration 150: places the animated body at the
# Meadow route start and films one run loop from the third-person camera
# (4 m behind, 1.8 m up). Six stills through the loop, plus one run-pose
# engine shot to sit beside iteration 149's standing one. It is evidence, not
# game code.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --audio-driver Dummy --script res://tools/qa/qa_player_run_still.gd -- <out-dir>
#
# Set QA_ALL_CLIPS=1 to also write one still per clip; those are for review and
# are not part of the delivered strip.
extends "res://tools/qa/qa_base.gd"

const MODEL := "res://assets/models/player.glb"
const RUN_PHASES := [0.0, 1.0 / 6.0, 2.0 / 6.0, 3.0 / 6.0, 4.0 / 6.0, 5.0 / 6.0]
const CLIP_FRAMES := {
	"idle": 0.25, "jump_up": 0.40, "fall": 0.0, "land": 0.27,
	"glide": 0.0, "grab": 1.0, "pull_up": 0.45, "interact": 0.55,
}


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _frames(6)
	game.hud.set_quality("medium")
	root.size = Vector2i(1280, 720)

	var packed := load(MODEL) as PackedScene
	_check(packed != null, "the player glb loads")
	if packed == null:
		return
	var body := packed.instantiate()
	root.add_child(body)
	var player: AnimationPlayer = null
	var skeleton: Skeleton3D = null
	for child: Node in body.find_children("*", "AnimationPlayer", true, false):
		player = child as AnimationPlayer
		break
	for child: Node in body.find_children("*", "Skeleton3D", true, false):
		skeleton = child as Skeleton3D
		break
	_check(player != null, "the glb carries the AnimationPlayer")
	_check(skeleton != null and skeleton.get_bone_count() == 20, "the glb carries the 20-bone rig")
	if player == null or skeleton == null:
		return
	var clips := player.get_animation_list()
	_check("run" in clips and clips.size() == 9, "the glb carries the 9 clips")

	var ground: float = game.island._ground_at(0.0, 28.0)
	var at := Vector3(0.0, ground + 0.02, 28.0)
	body.global_position = at
	body.rotation.y = PI
	var camera := Camera3D.new()
	camera.fov = 70.0
	camera.far = 310.0
	root.add_child(camera)
	camera.global_position = Vector3(0.0, ground + 1.8, 24.0)
	camera.look_at(at + Vector3(0, 1.05, 0))
	camera.make_current()
	print("STAGE ground=%.2f body=%s camera=%s" % [ground, str(at), str(camera.global_position)])

	if is_instance_valid(game.hud):
		game.hud.hide()
	if is_instance_valid(explorer.blaster):
		explorer.blaster.hide()
	await _frames(16)
	var live: Camera3D = root.get_camera_3d()
	_check(live == camera, "the third-person camera owns the viewport")

	_check(absf(player.get_animation("run").length - 0.4) < 0.001, "the run clip is 0.4 s long")
	for i in RUN_PHASES.size():
		_pose_at(player, "run", RUN_PHASES[i])
		await _frames(2)
		await _capture("run-%02d" % (i + 1))
		var path := out_dir.path_join("run-%02d.png" % (i + 1))
		_check(FileAccess.file_exists(path) and root.size == Vector2i(1280, 720),
			"run-%02d.png is written at 1280x720" % (i + 1))

	_pose_at(player, "run", 0.5)
	await _frames(2)
	await _capture("engine-back")
	_check(FileAccess.file_exists(out_dir.path_join("engine-back.png")), "engine-back.png is written")

	if OS.get_environment("QA_ALL_CLIPS") == "1":
		for clip: String in CLIP_FRAMES:
			_pose_at(player, clip, CLIP_FRAMES[clip])
			await _frames(2)
			await _capture("check-" + clip)


func _pose_at(player: AnimationPlayer, clip: String, phase: float) -> void:
	player.play(clip)
	player.seek(phase * player.get_animation(clip).length, true)
	player.pause()
