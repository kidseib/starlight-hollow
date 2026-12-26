extends "res://tools/qa/qa_base.gd"

## Piece 616 block three scratch capture: before/after stills of the four Words
## puzzle sites (Hollow Word Tree, Clapping Glade, Storykeeper's Tree,
## Storykeeper's Library) and the reworked Cove Great Shell posts. Windowed
## D3D12 1280x720, HUD hidden, one free camera per shot. Evidence only; not
## guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_616_block3_stills.gd -- <out dir> <prefix>

const SHOTS := [
	# zone, key, at, faceTo, approach distance, eye lift, target along, target lift
	["words", "hollow-tree", Vector2(-14, -30), Vector2(0, 0), 14.0, 1.6, 0.0, 5.0],
	["words", "rhythm-glade", Vector2(35, -18), Vector2(0, 0), 9.5, 1.6, 0.0, 3.2],
	["words", "story-tree", Vector2(34, 26), Vector2(18, 20), 11.0, 1.6, 0.0, 4.6],
	["words", "story-library", Vector2(-40, 12), Vector2(0, 12), 11.0, 1.6, 0.0, 4.6],
	["cove", "cove-gate-height", Vector2(32, 6), Vector2(0, 0), 6.5, 1.6, 0.0, 2.9],
	["cove", "cove-post-height", Vector2(32, 6), Vector2(0, 0), 4.4, 1.6, 0.0, 2.7],
]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := "616b3"
	for a in OS.get_cmdline_user_args():
		prefix = String(a)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	print("V616_ENV adapter=%s api=%s window=%s renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	var zone_now := ""
	for s: Array in SHOTS:
		var zone := String(s[0])
		if zone != zone_now:
			if not await _go(zone):
				print("V616_FAIL zone=%s" % zone)
				continue
			zone_now = zone
			await _seconds(1.0)
			if is_instance_valid(game.hud):
				game.hud.visible = false
		var island = game.island
		var at: Vector2 = s[2]
		var to: Vector2 = s[3]
		var gy: float = island._terrain_height(at.x, at.y)
		var away := Vector2(at.x - to.x, at.y - to.y).normalized()
		var eye := Vector3(at.x - away.x * float(s[4]), gy + float(s[5]), at.y - away.y * float(s[4]))
		var target := Vector3(at.x + away.x * float(s[6]), gy + float(s[7]), at.y + away.y * float(s[6]))
		await _shot(tree, eye, target, "%s-%s" % [prefix, String(s[1])])
	print("V616_DONE")
	_complete()


func _shot(tree: Node, eye: Vector3, target: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(6)
	await _capture(name)
	print("V616_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
