extends SceneTree

## Piece 493 guard: every zone's flow line can be walked from its spawn to its
## main activity without a blocker. The line follows spawn -> landmark (or
## centre in the hub) and samples a 0.32 m sphere at child chest height every
## 0.5 m, on physics layer 1, stopping 3.4 m before the activity so the
## landmark's own base is not called a blocker. Runs headless.

const GAME := preload("res://world/meadow.tscn")
const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
const RADIUS := 0.32
const STEP := 0.5
const GOAL_MARGIN := 3.4

var errors := 0
var checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
	print("FLOWGUARD %s %s" % ["PASS" if ok else "FAIL", label])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var game = GAME.instantiate()
	game.save_base = "user://flow-guard-493-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(6)
	game._begin_play()
	await _frames(16)
	var explorer = game.explorer
	var shape := SphereShape3D.new()
	shape.radius = RADIUS
	for zone in ZONES:
		if game.island.id != zone:
			game._travel(zone)
			await _frames(30)
			for i in 240:
				if game.island.id == zone:
					break
				await physics_frame
			await physics_frame
			await physics_frame
			await _frames(10)
		var island = game.island
		if island == null or island.id != zone:
			_check(false, "reached %s" % zone)
			continue
		var definition: Dictionary = island.definition
		var spawn := AdventureContent.vec(definition.spawn)
		var goal := AdventureContent.vec(definition.get("center", [0, 0, 0]))
		var landmark: Dictionary = definition.get("landmark", {})
		if landmark.has("at"):
			goal = AdventureContent.vec(landmark.at)
		var flat := Vector2(goal.x - spawn.x, goal.z - spawn.z)
		var length := flat.length()
		var walk_len := maxf(0.0, length - GOAL_MARGIN)
		var samples := maxi(1, int(floor(walk_len / STEP)))
		var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
		var blocked := 0
		var first := ""
		for i in samples + 1:
			var t := float(i) / float(maxi(samples, 1))
			var point := spawn.lerp(goal, (walk_len * t) / maxf(length, 0.001))
			var gy: float = float(island._ground_at(point.x, point.z))
			if not is_finite(gy):
				gy = point.y
			# Find the walkable surface, not only the terrain: the Falls steps and
			# landing are a walkable ramp, and a chest sphere must stand on their
			# top surface rather than inside the raised slab.
			var floor_y := gy
			# Use the highest walkable surface within the child's 0.32 m radius:
			# at a stair or landing edge the child stands on the higher slab and
			# steps off it, so the chest sphere must rise with that slab.
			for off in [Vector3.ZERO, Vector3(RADIUS, 0, 0), Vector3(-RADIUS, 0, 0), Vector3(0, 0, RADIUS), Vector3(0, 0, -RADIUS)]:
				var probe: Vector3 = point + off
				var down := PhysicsRayQueryParameters3D.create(Vector3(probe.x, gy + 2.5, probe.z), Vector3(probe.x, gy - 2.0, probe.z), 1)
				down.exclude = [explorer.get_rid()] if explorer is CollisionObject3D else []
				var floor_hit: Dictionary = space.intersect_ray(down)
				if not floor_hit.is_empty():
					var fy: float = float((floor_hit.get("position", Vector3.ZERO) as Vector3).y)
					if fy >= gy and fy <= gy + 1.8 and fy > floor_y:
						floor_y = fy
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = shape
			query.transform = Transform3D(Basis.IDENTITY, Vector3(point.x, floor_y + 0.95, point.z))
			query.collision_mask = 1
			query.exclude = [explorer.get_rid()] if explorer is CollisionObject3D else []
			var hit: Array = space.intersect_shape(query, 4)
			if not hit.is_empty():
				blocked += 1
				if first.is_empty():
					var col = hit[0].get("collider")
					first = "%.1f m at %s" % [walk_len * t, str(col.get_path()) if col is Node else str(col)]
		print("FLOWGUARD zone=%s line=%.1f m checked=%.1f m samples=%d blocked=%d%s" % [
			zone, length, walk_len, samples + 1, blocked,
			("" if first.is_empty() else " first=" + first)])
		_check(blocked == 0, "%s spawn -> activity line has no blocker (%.1f m, %d samples)" % [zone, walk_len, samples + 1])
	game.queue_free()
	await _frames(2)
	print("Zone flow guard: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
