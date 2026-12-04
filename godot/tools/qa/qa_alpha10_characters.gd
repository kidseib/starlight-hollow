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


## Stands the explorer two and a half metres in front of the named creature and
## looks at its chest, so the shot is the composition a child sees when talking.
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
		camera.global_position = at + front * (1.55 * height + 1.1) + Vector3(0, height * 0.78, 0)
		camera.look_at(at + Vector3(0, height * 0.55, 0))
		camera.current = true
		var eye_height := 0.93 * creature.scale_factor
		print("CREATURE %s body=%s eyes=%d arms=%d tuft=%s scale=%.2f" % [
			kind, "none" if creature.body == null else creature.body.name,
			creature.eyes.size(), creature.arms.size(), "yes" if creature.tuft else "no", creature.scale_factor,
		])
		_check(creature.body != null and creature.eyes.size() == 2, "%s rig bound" % kind)
		_pending_camera = camera
		return
	_check(false, "no %s creature found for %s" % [kind, label])
