extends "res://tools/qa/qa_base.gd"

## Piece 617 scratch capture: player-height and side stills of the four look
## fixes (Hollow Word Tree crown, Grove and Hollow capstone on the lintel, Cove
## Great Shell lintel and valve ridges). Windowed D3D12 1280x720, HUD hidden,
## one free camera per shot. Evidence only; not guarded, not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_617_stills.gd -- <out dir>

const SHOTS := [
	# zone, key, at, faceTo, eye local x, eye height (0 = terrain + 1.6 m, else gate ground + y), eye front distance, target local x, target height (above gate ground)
	["words", "617-hollow-tree-height", Vector2(-14, -30), Vector2(0, 0), 0.0, 0.0, 12.0, 0.0, 5.2],
	["words", "617-hollow-tree-crown", Vector2(-14, -30), Vector2(0, 0), 0.0, 0.0, 7.5, 0.0, 6.6],
	["grove", "617-grove-cap-height", Vector2(36, 16), Vector2(0, 0), 0.0, 0.0, 5.5, 0.0, 4.85],
	["grove", "617-grove-cap-side", Vector2(36, 16), Vector2(0, 0), -3.0, 4.95, 1.0, 0.0, 5.0],
	["hollow", "617-hollow-cap-height", Vector2(-18, 22), Vector2(0, 0), 0.0, 0.0, 5.5, 0.0, 4.85],
	["hollow", "617-hollow-cap-side", Vector2(-18, 22), Vector2(0, 0), -3.0, 4.95, 1.0, 0.0, 5.0],
	["cove", "617-cove-gate-height", Vector2(32, 6), Vector2(0, 0), 0.0, 0.0, 6.5, 0.0, 2.9],
	["cove", "617-cove-lintel-side", Vector2(32, 6), Vector2(0, 0), -3.4, 4.15, 0.7, 0.0, 4.35],
	["cove", "617-cove-ridges-height", Vector2(32, 6), Vector2(0, 0), 0.0, 0.0, 3.8, 0.0, 2.0],
]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := "617"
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
	print("V617_ENV adapter=%s api=%s window=%s renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	var zone_now := ""
	for s: Array in SHOTS:
		var zone := String(s[0])
		if zone != zone_now:
			if not await _go(zone):
				print("V617_FAIL zone=%s" % zone)
				continue
			zone_now = zone
			await _seconds(1.0)
			if is_instance_valid(game.hud):
				game.hud.visible = false
		var island = game.island
		var at: Vector2 = s[2]
		var to: Vector2 = s[3]
		var gy: float = island._terrain_height(at.x, at.y)
		var fwd := (to - at).normalized()
		var right := Vector2(fwd.y, -fwd.x)
		var lx := float(s[4])
		var lz := float(s[6])
		var ex := at.x + right.x * lx + fwd.x * lz
		var ez := at.y + right.y * lx + fwd.y * lz
		var eye_y: float = (island._terrain_height(ex, ez) + 1.6) if float(s[5]) == 0.0 else (gy + float(s[5]))
		var eye := Vector3(ex, eye_y, ez)
		var tx := at.x + right.x * float(s[7]) + fwd.x * 0.0
		var tz := at.y + right.y * float(s[7])
		var target := Vector3(tx, gy + float(s[8]), tz)
		await _shot(tree, eye, target, "%s-%s" % [prefix, String(s[1])])
	print("V617_DONE")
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
	print("V617_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
