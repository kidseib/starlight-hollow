# Alpha 10.1 character evidence: the Blender-sculpted Mossy Puff and Grove
# Guardian as the child actually meets them, eyes and brows included.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_alpha10_characters.gd -- build/qa/characters
extends "res://tools/qa/qa_base.gd"

var _pending_camera: Camera3D


func _restore_camera() -> void:
	if is_instance_valid(_pending_camera):
		_pending_camera.queue_free()
	_pending_camera = null
	var player_camera := explorer.get_node_or_null("Camera3D") as Camera3D
	if player_camera:
		player_camera.current = true


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	_face_creature("mossy", "mossy")
	await _frames(4)
	await _capture("mossy-meadow")
	_restore_camera()
	await _frames(2)

	game.island.unlock_hollow()
	_cross_arch("grove")
	await _frames(24)
	_face_creature("guardian", "guardian")
	await _frames(4)
	await _capture("guardian-grove")
	_restore_camera()

	# A letterling next to its arch socket, because the fliers were resized by
	# the rig fix and nothing else in the game asserts their size.
	_face_creature("letterling", "letterling")
	await _frames(4)
	await _capture("letterling-grove")
	_restore_camera()
	_check(true, "character captures written to " + out_dir)


func _clear_view(from: Vector3, to: Vector3, creature: Node3D) -> bool:
	var space := creature.get_world_3d().direct_space_state
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to))
	if hit.is_empty():
		return true
	var collider := hit.get("collider") as Node
	return collider != null and (collider == creature or creature.is_ancestor_of(collider))


## Puts a camera at a child's eye height in front of the named creature, so the
## shot is the composition a child sees when talking to it.
func _face_creature(kind: String, label: String) -> void:
	for node in root.find_children("*", "StorybookCreature", true, false):
		var creature := node as StorybookCreature
		if creature == null or creature.kind != kind:
			continue
		var at := creature.global_position
		# A dedicated eye-height camera, not the player rig: the player's camera
		# sits where the explorer happens to be standing, which framed the
		# creature from above and made the proportions impossible to judge.
		var front := creature.global_transform.basis.z.normalized()
		var height := creature.scale_factor * 1.06
		var camera := Camera3D.new()
		camera.fov = 48.0
		root.add_child(camera)
		# Try a few angles around the front and keep the first with a clear line
		# of sight: the first letterling shot was framed through a bush.
		# Aim at the chest, not the head: a ray to head height sails over the
		# foreground boulder that actually hides the body.
		var aim := at + Vector3(0, height * 0.40, 0)
		var radius := 1.35 * height + 0.9
		var chosen := at + front * radius + Vector3(0, height * 0.62, 0)
		for turn in [0.0, -0.5, 0.5, -1.0, 1.0, PI]:
			var spot := at + front.rotated(Vector3.UP, turn) * radius + Vector3(0, height * 0.62, 0)
			if _clear_view(spot, aim, creature):
				chosen = spot
				break
		camera.global_position = chosen
		camera.look_at(at + Vector3(0, height * 0.55, 0))
		camera.current = true
		print("CREATURE %s body=%s eyes=%d arms=%d tuft=%s scale=%.2f" % [
			kind, "none" if creature.body == null else creature.body.name,
			creature.eyes.size(), creature.arms.size(), "yes" if creature.tuft else "no", creature.scale_factor,
		])
		_check(creature.body != null and creature.eyes.size() == 2, "%s rig bound" % kind)
		_pending_camera = camera
		return
	_check(false, "no %s creature found for %s" % [kind, label])
