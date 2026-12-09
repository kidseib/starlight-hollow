extends "res://tools/qa/qa_base.gd"

## Measures whether a child can see the Grove star and the Words pebble from
## the arrival path, before touching placement: screen position and how many of
## nine rays from the eye to a 0.5 m box around the object reach it unblocked.
##
## A treasure has no collider, so a clear ray means nothing else is in front.
## Prints one VIS line per distance; no pass/fail, this is a measurement.

const ZONES := {
	"grove": {"secret": Vector3(3.2, -0.1, 26.0), "axis": Vector3(0.0, 0.0, 1.0)},
	"words": {"secret": Vector3(3.0, 0.12, 26.5), "axis": Vector3(0.0, 0.0, 1.0)},
}


func _scenario() -> void:
	await _control()
	await _scan("grove")
	await _scan("words")


func _scan(zone: String) -> void:
	if game.island.id != zone:
		if zone != "meadow" and _portal(zone) == null:
			await _travel("meadow")
		await _travel(zone)
	await _frames(10)
	var spec: Dictionary = ZONES[zone]
	var secret: Vector3 = spec.secret
	# The secret's real node may sit higher than the declared point; use it.
	for key in game.island.secrets:
		if String(key) == zone + ("-arch-star" if zone == "grove" else "-gate-pebble"):
			secret = game.island.secrets[key].global_position
	print("VIS %s node=%s" % [zone, str(secret.round())])
	for d: float in [10.0, 8.0, 6.0, 4.0, 2.0]:
		var pos: Vector3 = secret - spec.axis * d
		pos.y = 0.0
		await _walk_to(pos, 0.6, 15.0)
		await _turn_to(secret, 0.03)
		await _pitch_to(secret)
		await _seconds(0.2)
		var camera := explorer.camera
		var px := camera.unproject_position(secret)
		var on_screen := camera.get_viewport().get_visible_rect().has_point(px) and not camera.is_position_behind(secret)
		var clear := _clear_share(secret)
		if d == 6.0:
			await _capture(zone + "-path")
		if d == 2.0:
			await _capture(zone + "-close")
		print("VIS %s d=%.0f eye=%.2f gap=%.1f on_screen=%s px=(%d,%d) clear=%d/9" % [
			zone, d, camera.global_position.y, game.explorer.global_position.distance_to(secret),
			str(on_screen), int(px.x), int(px.y), clear])


func _clear_share(at: Vector3) -> int:
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var eye := explorer.camera.global_position
	var clear := 0
	for ox: float in [-0.5, 0.0, 0.5]:
		for oy: float in [-0.5, 0.0, 0.5]:
			var p := at + Vector3(ox, oy, 0.0)
			var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, p, 1))
			if hit.is_empty() or eye.distance_to(hit.position) > eye.distance_to(p) - 0.05:
				clear += 1
	return clear


func _travel(zone: String) -> void:
	if _portal(zone) == null and game.island.id != "meadow":
		await _travel("meadow")
	var portal := _portal(zone)
	if portal == null:
		print("VIS no portal to %s from %s" % [zone, game.island.id])
		return
	await _walk_to(portal.global_position, 8.0, 40.0)
	game._travel(zone)
	await _seconds(1.8)


func _portal(destination: String) -> Node3D:
	for node in game.island.portals:
		var arch := node as Node3D
		if arch != null and String(arch.get_meta("destination", "")) == destination:
			return arch
	return null


func _control() -> void:
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	print("VIS control_after=%.1f s" % (waited / 60.0))
