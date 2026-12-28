extends "res://tools/qa/qa_base.gd"

## Piece 641 stills: the hub from the load-in eye at the real spawn, and the
## Star Tree portrait after its move off the hub axis to (-8, -5).


func _scenario() -> void:
	await _skip_cinematic()
	await _seconds(0.6)
	_ensure_playing()
	# Let the Play intro overlay finish its fade so the still is the plain HUD.
	await _seconds(4.0)
	# 1. The load-in eye: the real spawn point (0, ground, 30) looking at the hub.
	var spawn: Vector3 = AdventureContent.vec(game.catalog.zones["meadow"].get("spawn", [0, 0, 30]))
	explorer.global_position = Vector3(spawn.x, game.island._ground_at(spawn.x, spawn.z) + 0.05, spawn.z)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	var hub_look := Vector3(0.0, 2.2, 0.0)
	await _turn_to(hub_look, 0.05)
	await _pitch_to(hub_look)
	await _seconds(0.8)
	var tree: Node3D = game.world.find_child("star_tree_alpha8", true, false) as Node3D
	print("STILL641 load_in eye=%s spawn=%s yaw=%.1f tree=%s" % [
		str(explorer.camera.global_position.round()), str(explorer.global_position.round()),
		rad_to_deg(explorer.global_rotation.y), str(tree.global_position.round()) if tree != null else "none"])
	await _capture("641-hub-load-in")
	# 2. Star Tree portrait: the child stands 13 m south-east of the trunk (tree
	# + (8.0, 10.3)) and the shot looks 4.5 m up the tree (the lowest look that
	# keeps the top star in frame: top_px 15, base_px 445 of 720). height_at is the
	# terrain height, not a ray: the trunk collider sits on the axis and
	# answered a ray with its own top (y 8.0), which tilted the first close-up
	# at the sky.
	var tx: float = MeadowWorld.STAR_TREE_X + 8.0
	var tz: float = MeadowWorld.STAR_TREE_Z + 10.3
	var base_y: float = game.world.height_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z)
	explorer.global_position = Vector3(tx, game.world.height_at(tx, tz) + 0.05, tz)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	var look := Vector3(MeadowWorld.STAR_TREE_X, base_y + 4.5, MeadowWorld.STAR_TREE_Z)
	await _turn_to(look, 0.05)
	await _pitch_to(look)
	await _seconds(0.8)
	var top_p: Vector2 = explorer.camera.unproject_position(Vector3(MeadowWorld.STAR_TREE_X, 16.25, MeadowWorld.STAR_TREE_Z))
	var low_p: Vector2 = explorer.camera.unproject_position(Vector3(MeadowWorld.STAR_TREE_X, base_y, MeadowWorld.STAR_TREE_Z))
	var left_p: Vector2 = explorer.camera.unproject_position(Vector3(MeadowWorld.STAR_TREE_X - 7.7, base_y + 9.0, MeadowWorld.STAR_TREE_Z))
	var right_p: Vector2 = explorer.camera.unproject_position(Vector3(MeadowWorld.STAR_TREE_X + 7.7, base_y + 9.0, MeadowWorld.STAR_TREE_Z))
	var box := AABB()
	var first := true
	if tree != null:
		for node in tree.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi.mesh == null:
				continue
			var b: AABB = mi.global_transform * mi.get_aabb()
			box = b if first else box.merge(b)
			first = false
	print("STILL641 close stand=%s cam=%s look=%s base_y=%.2f tree=%s fov=%.1f" % [
		str(explorer.global_position.round()), str(explorer.camera.global_position.round()),
		str(look.round()), base_y, str(tree.global_position.round()) if tree != null else "none", explorer.camera.fov])
	if not first:
		print("STILL641 close tree_box min=(%.2f, %.2f, %.2f) max=(%.2f, %.2f, %.2f) dist=%.2f m" % [
			box.position.x, box.position.y, box.position.z, box.end.x, box.end.y, box.end.z,
			Vector2(explorer.global_position.x - MeadowWorld.STAR_TREE_X, explorer.global_position.z - MeadowWorld.STAR_TREE_Z).length()])
	print("STILL641 close frame(720): top_px=%.0f base_px=%.0f left_px=%.0f right_px=%.0f" % [top_p.y, low_p.y, left_p.x, right_p.x])
	await _capture("641-star-tree-close")
	_complete()
