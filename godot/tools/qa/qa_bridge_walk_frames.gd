extends "res://tools/qa/qa_base.gd"

## The bridge as the child sees it: walk in from 12 m and shoot every metre.
##
## This does not park a free camera. It places the child on path 4 twelve metres
## from the near deck end, faces him at the crown and holds forward. Each time
## his distance to the crown crosses a whole metre it captures the frame through
## his own camera, so every still is the first-person view he controls.

const BRIDGE := Vector3(-13.0, -1.36, 7.5)
const ALONG := Vector2(0.625, 0.781)


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("WALKF no world")
		return
	var start_along := 4.2 + 12.0
	var sx := BRIDGE.x + ALONG.x * start_along
	var sz := BRIDGE.z + ALONG.y * start_along
	game.explorer.global_position = Vector3(sx, world.height_at(sx, sz) + 0.05, sz)
	game.explorer.velocity = Vector3.ZERO
	# Yaw only: tilting the body also tilts the head, which pitched the shots
	# at the sky. The camera keeps its normal near-level pitch.
	var here: Vector3 = game.explorer.global_position
	var dx: float = BRIDGE.x - here.x
	var dz: float = BRIDGE.z - here.z
	game.explorer.rotation.y = atan2(-dx, -dz)
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.06
	await _frames(10)
	# The child's own camera, no free camera anywhere in this probe.
	if game.explorer.camera:
		game.explorer.camera.make_current()
	await _frames(2)
	var axis := Vector2(ALONG.x, ALONG.y)
	var next_metre := 12
	Input.action_press("forward")
	for i in 900:
		await physics_frame
		var p: Vector3 = game.explorer.global_position
		var along := (p.x - BRIDGE.x) * axis.x + (p.z - BRIDGE.z) * axis.y
		var metres := int(floor(along - 4.2))
		if metres <= next_metre and next_metre >= 0:
			# Stop for the shot so the label is the true distance, then walk on.
			Input.action_release("forward")
			await _frames(3)
			var q: Vector3 = game.explorer.global_position
			var qalong := (q.x - BRIDGE.x) * axis.x + (q.z - BRIDGE.z) * axis.y
			print("WALKF at %dm along=%.1f y=%.2f lateral=%.2f" % [
				next_metre, qalong, q.y,
				absf((q.x - BRIDGE.x) * axis.y - (q.z - BRIDGE.z) * axis.x)])
			await _capture("walkf-%02dm" % next_metre)
			next_metre = int(floor(qalong - 4.2)) - 1
			Input.action_press("forward")
		if along < 2.0:
			break
	Input.action_release("forward")
	print("WALKF done")
