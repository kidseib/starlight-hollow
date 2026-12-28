extends "res://tools/qa/qa_base.gd"

## Piece 641 stills: the hub from the load-in eye at the real spawn, and the
## Star Tree close up after its move off the hub axis to (-8, -5).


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
	# 2. Star Tree close up: 8.5 m south-east of the trunk, facing the tree face.
	var tx: float = MeadowWorld.STAR_TREE_X + 2.0
	var tz: float = MeadowWorld.STAR_TREE_Z + 8.5
	explorer.global_position = Vector3(tx, game.island._ground_at(tx, tz) + 0.05, tz)
	explorer.velocity = Vector3.ZERO
	await _frames(4)
	var look := Vector3(MeadowWorld.STAR_TREE_X, game.island._ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z) + 3.6, MeadowWorld.STAR_TREE_Z)
	await _turn_to(look, 0.05)
	await _pitch_to(look)
	await _seconds(0.8)
	print("STILL641 close stand=%s look=%s" % [str(explorer.global_position.round()), str(look.round())])
	await _capture("641-star-tree-close")
	_complete()
