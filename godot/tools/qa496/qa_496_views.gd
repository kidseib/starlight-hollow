extends "res://tools/qa/qa_base.gd"

## Piece 496 free-camera stills of the roof intersection and flicker spots that
## the 496 scan lists. Evidence only; not in the suite and not a guard.
##
## Run (windowed D3D12 1280x720):
##   godot --path godot --audio-driver Dummy --resolution 1280x720 \
##     --script res://tools/qa496/qa_496_views.gd -- <out dir>
##
## Optional: STARLIGHT_QA_496_TAG=<prefix> puts the prefix before each file.

## Piece 496 before/after pairs. The locked-arch bramble (lock thicket) is
## fixed in all seven zones; the Storysong stage top trim is fixed in Words.
## Same target and camera offset for the before and after run.
const SPOTS := {
	"meadow": [
		["arch-lock", Vector3(-2.0, 1.5, -42.0), Vector3(1.2, 0.6, 6.0)],
	],
	"grove": [
		["arch-lock", Vector3(2.0, 1.4, 46.0), Vector3(1.2, 0.6, 6.0)],
	],
	"falls": [
		["arch-lock", Vector3(2.0, 2.5, 46.0), Vector3(1.2, 0.6, 6.0)],
	],
	"peaks": [
		["arch-lock", Vector3(2.0, 1.0, 46.0), Vector3(1.2, 0.6, 6.0)],
	],
	"words": [
		["arch-lock", Vector3(2.0, 1.9, 46.0), Vector3(1.2, 0.6, 6.0)],
		["storysong-roof", Vector3(-1.2, 5.2, 12.95), Vector3(1.6, 0.6, 6.2)],
	],
	"cove": [
		["arch-lock", Vector3(2.0, 2.4, 46.0), Vector3(1.2, 0.6, 6.0)],
	],
	"hollow": [
		["arch-lock", Vector3(-2.0, 0.3, -36.0), Vector3(1.2, 0.6, 6.0)],
	],
}


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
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
	var tag := OS.get_environment("STARLIGHT_QA_496_TAG")
	print("V496_ENV adapter=%s api=%s window=%s renderer=%s tag=%s" % [
		RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), str(root.size),
		str(ProjectSettings.get_setting("rendering/renderer/rendering_method", "")), tag])
	for zone in SPOTS.keys():
		if not await _go(zone):
			print("V496_FAIL zone=%s" % zone)
			continue
		await _seconds(1.0)
		for entry in SPOTS[zone]:
			var name: String = str(zone) + "-" + String(entry[0])
			if not tag.is_empty():
				name = tag + name
			await _view(name, entry[1], entry[2])
	print("V496_DONE")
	_complete()


func _view(name: String, target: Vector3, offset: Vector3) -> void:
	var cam := Camera3D.new()
	cam.fov = 55.0
	cam.near = 0.05
	cam.far = 700.0
	game.add_child(cam)
	cam.global_position = target + offset
	cam.look_at(target, Vector3.UP)
	cam.make_current()
	await _frames(8)
	await _capture(name)
	print("V496_SHOT %s cam=(%.2f,%.2f,%.2f) target=(%.2f,%.2f,%.2f)" % [
		name, cam.global_position.x, cam.global_position.y, cam.global_position.z, target.x, target.y, target.z])
	cam.queue_free()
	await _frames(1)
