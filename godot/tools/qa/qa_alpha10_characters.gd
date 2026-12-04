# Alpha 10.1 character evidence: the Blender-sculpted Mossy Puff and Grove
# Guardian as the child actually meets them, eyes and brows included.
#
#   Godot_v4.7.2-stable_win64_console.exe --path godot --resolution 1280x720 \
#     --script res://tools/qa/qa_alpha10_characters.gd -- build/qa/characters
extends "res://tools/qa/qa_base.gd"


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(8)
	_unlock_all()
	_face_creature("mossy", "mossy")
	await _capture("mossy-meadow")

	game.island.unlock_hollow()
	_cross_arch("grove")
	await _frames(24)
	_face_creature("guardian", "guardian")
	await _capture("guardian-grove")
	_check(true, "character captures written to " + out_dir)


## Stands the explorer two and a half metres in front of the named creature and
## looks at its chest, so the shot is the composition a child sees when talking.
func _face_creature(kind: String, label: String) -> void:
	for node in root.find_children("*", "StorybookCreature", true, false):
		var creature := node as StorybookCreature
		if creature == null or creature.kind != kind:
			continue
		var at := creature.global_position
		# The sculpt's face is on local +Z, so that is the side to stand on.
		var front := creature.global_transform.basis.z.normalized()
		var side := creature.global_transform.basis.x.normalized()
		var eye_height := 0.93 * creature.scale_factor
		explorer.global_position = at + front * 3.1 + side * 0.85 + Vector3(0, 0.15, 0)
		_aim_at(at + Vector3(0, eye_height, 0))
		print("CREATURE %s body=%s eyes=%d arms=%d tuft=%s scale=%.2f" % [
			kind, "none" if creature.body == null else creature.body.name,
			creature.eyes.size(), creature.arms.size(), "yes" if creature.tuft else "no", creature.scale_factor,
		])
		_check(creature.body != null and creature.eyes.size() == 2, "%s rig bound" % kind)
		return
	_check(false, "no %s creature found for %s" % [kind, label])
