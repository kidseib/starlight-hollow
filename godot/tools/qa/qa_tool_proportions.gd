extends "res://tools/qa/qa_base.gd"

## Playtest evidence for held-tool proportions. The tester reported that the
## Starbolt's size compared with the Leafwhisk was wrong. Each tool is held in
## the same camera and spot, its projected height is printed, and both stills
## are captured for the build record.

const BLASTER_SCALE := Vector3(0.48, 0.48, 0.48)
const WHISK_SCALE := Vector3.ONE
const TAN_HALF_FOV := 0.7002075


func _scenario() -> void:
	for i in 3000:
		if explorer.active and game.entered and not game.warmup_running:
			break
		await physics_frame
	await _skip_cinematic()
	await _frames(6)
	_check(explorer.active and game.entered and not game.warmup_running, "The child is in control after the covered warmup")
	_check(root.get_camera_3d() == explorer.camera, "The player camera is current after the warmup")
	var spot := Vector3(0.0, game._ground_at(0.0, 24.0) + 0.08, 24.0)
	explorer.global_position = spot
	explorer.rotation.y = 0.0
	explorer.camera.make_current()
	_aim_at(Vector3(0, 3.2, 0))
	var hud_was: bool = game.hud.visible
	game.hud.visible = false
	await _frames(10)
	_check(explorer.blaster.visible and not explorer.whisk.visible, "The Starbolt is held")
	_report("Starbolt", explorer.blaster, BLASTER_SCALE)
	await _capture("proportions-01-starbolt-held")
	await _tap(KEY_Q)
	await _frames(6)
	_check(explorer.using_whisk and explorer.whisk.visible and not explorer.blaster.visible, "The Leafwhisk is held")
	_report("Leafwhisk", explorer.whisk, WHISK_SCALE)
	await _capture("proportions-02-leafwhisk-held")
	await _tap(KEY_Q)
	await _frames(4)
	game.hud.visible = hud_was
	game.hud.queue_redraw()


## Print the authored size, the scale applied by the scene and the projected
## share of screen height at the tool's distance from the eye.
func _report(label: String, root: Node3D, scene_scale: Vector3) -> void:
	var authored := _bounds(root, false).size
	var held := _bounds(root, true).size
	var distance := -root.position.z
	var share := held.y / (2.0 * distance * TAN_HALF_FOV)
	_note("%s authored=%s held=%s distance=%.2f projected_height=%.3f (%.0f%%)" % [
		label, str(authored), str(held), distance, share, share * 100.0])
	_note("%s scene_scale=%s" % [label, str(scene_scale)])


func _bounds(root: Node3D, global: bool) -> AABB:
	var total := AABB()
	var first := true
	for mesh: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		var box: AABB = mesh.global_transform * mesh.get_aabb() if global else mesh.get_aabb()
		total = box if first else total.merge(box)
		first = false
	return total
