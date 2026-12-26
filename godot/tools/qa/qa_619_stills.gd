extends "res://tools/qa/qa_base.gd"

## Piece 619 scratch capture: before/after stills of the three look nits
## (Meadow Cove/Grove arch signs from the bridge and the lantern path, Cove
## Great Shell ridge arc ends, Hollow Word Tree crown). Windowed D3D12
## 1280x720, HUD hidden, one free camera per shot. Evidence only; not guarded,
## not in the suite.
##
## Run: godot --path godot --audio-driver Dummy --resolution 1280x720 \
##   --script res://tools/qa/qa_619_stills.gd -- <out dir>
## Name prefix: env S619_PREFIX (default "619").

const SHOTS := [
	# zone, key, at, faceTo, eye local x, eye height (0 = terrain + 1.6 m, else gate ground + y), eye front distance, target local x, target height (above gate ground)
	["cove", "cove-gate-height", Vector2(32, 6), Vector2(0, 0), 0.0, 0.0, 6.5, 0.0, 2.9],
	["cove", "cove-lintel-side", Vector2(32, 6), Vector2(0, 0), -3.4, 4.15, 0.7, 0.0, 4.35],
	["cove", "cove-ridges-height", Vector2(32, 6), Vector2(0, 0), 0.0, 0.0, 3.8, 0.0, 2.0],
	["cove", "cove-ridges-side", Vector2(32, 6), Vector2(0, 0), -2.35, 1.75, 1.1, 0.0, 2.0],
	["cove", "cove-arc-close", Vector2(32, 6), Vector2(0, 0), -0.9, 1.55, 1.6, 0.0, 1.9],
	["words", "hollow-tree-height", Vector2(-14, -30), Vector2(0, 0), 0.0, 0.0, 12.0, 0.0, 5.2],
	["words", "hollow-tree-crown", Vector2(-14, -30), Vector2(0, 0), 0.0, 0.0, 7.5, 0.0, 6.6],
	["words", "hollow-tree-crown-close", Vector2(-14, -30), Vector2(0, 0), 0.0, 0.0, 5.6, 0.0, 6.9],
]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	var prefix := OS.get_environment("S619_PREFIX")
	if prefix.is_empty():
		prefix = "619"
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
	print("V619_ENV adapter=%s api=%s window=%s renderer=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", ""))])
	var tree: Node = game.get_tree().current_scene if game.get_tree().current_scene != null else game
	# --- Meadow: the two arch signs from the pond bridge and the lantern path.
	if game.island.id != "meadow":
		await _go("meadow")
	await _seconds(0.8)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _meadow_shots(tree, prefix)
	if OS.get_environment("S619_MEADOW_ONLY") == "1":
		print("V619_DONE")
		_complete()
		return
	# --- Cove and Words: the 617 look stands.
	var zone_now := "meadow"
	for s: Array in SHOTS:
		var zone := String(s[0])
		if zone != zone_now:
			if not await _go(zone):
				print("V619_FAIL zone=%s" % zone)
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
		await _shot(tree, eye, target, "%s-%s" % [prefix, String(s[1])], 58.0)
	print("V619_DONE")
	_complete()


func _meadow_shots(tree: Node, prefix: String) -> void:
	var island = game.island
	var lantern: Node = game.find_child("BridgeLantern", true, false)
	if not is_instance_valid(lantern):
		print("V619_NO_LANTERN")
		return
	var meadow_node: Node = lantern.get_parent().get_parent()
	meadow_node._apply_bridge_lantern(true, false)
	var gate: Vector3 = meadow_node.world.arch_point()
	var toward_deck := Vector3(PondBridgeFrame.CENTRE.x - gate.x, 0.0, PondBridgeFrame.CENTRE.z - gate.z).normalized()
	var stand: Vector3 = gate + toward_deck * 4.4 - Vector3(toward_deck.z, 0.0, -toward_deck.x) * 0.70
	var drop: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		Vector3(stand.x, stand.y + 8.0, stand.z), Vector3(stand.x, stand.y - 8.0, stand.z), 1)
	var floor: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(drop)
	stand.y = (float(floor.position.y) if not floor.is_empty() else float(meadow_node.world.height_at(stand.x, stand.z))) + 0.06
	# Same free camera as boot still 170-09.
	var eye_a: Vector3 = gate + toward_deck * 7.8
	eye_a.y = stand.y + 2.9
	var target_a := Vector3(gate.x, float(meadow_node.world.height_at(gate.x, gate.z)) + 1.1, gate.z)
	await _shot(tree, eye_a, target_a, "%s-sign-bridge" % prefix, 72.0)
	# Player eye height on the far-bank path beside the bridge lantern.
	var eye_b := Vector3(-20.4, float(meadow_node.world.height_at(-20.4, 2.0)) + 1.5, 2.0)
	var target_b := Vector3(-28.5, eye_b.y + 5.0, -6.0)
	await _shot(tree, eye_b, target_b, "%s-sign-lantern-player" % prefix, 72.0)
	# Player eye height on the worn Grove path, a side approach.
	var eye_c := Vector3(-20.0, float(meadow_node.world.height_at(-20.0, 0.8)) + 1.5, 0.8)
	var target_c := Vector3(-28.0, eye_c.y + 5.2, -5.5)
	await _shot(tree, eye_c, target_c, "%s-sign-path-side" % prefix, 72.0)


func _shot(tree: Node, eye: Vector3, target: Vector3, name: String, fov: float) -> void:
	var cam := Camera3D.new()
	cam.fov = fov
	cam.near = 0.05
	cam.far = 600.0
	tree.add_child(cam)
	cam.global_position = eye
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(6)
	await _capture(name)
	print("V619_STILL %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, eye.x, eye.y, eye.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
