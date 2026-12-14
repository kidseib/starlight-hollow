extends "res://tools/qa/qa_base.gd"

## 288: where a puff use stands. For each zone it prints the use's own anchor
## (before any move), its distance to every lesson station, and a table of
## candidate spots with their ground, their nearest station, and whether the
## child's body fits there. Then it stands the child at each candidate's approach
## and asks the game's own chase camera what is in the frame: which stations, and
## how much of the picture is the station's own dress.
##
##   qa.ps1 -Out build/qa/288/places -Scenario tools/qa/qa_288_places.gd

const CANDIDATES := {
	"falls": [
		Vector3(-27.0, 0.0, 3.0),
		Vector3(-25.0, 0.0, 6.0),
		Vector3(-28.0, 0.0, 11.0),
		Vector3(-6.0, 0.0, 27.0),
		Vector3(27.0, 0.0, 1.0),
		Vector3(24.0, 0.0, 6.0),
		Vector3(25.0, 0.0, -6.0),
	],
	"words": [
		Vector3(-27.0, 0.0, 4.0),
		Vector3(-28.0, 0.0, 9.0),
		Vector3(-8.0, 0.0, 28.0),
		Vector3(8.0, 0.0, 28.0),
		Vector3(26.0, 0.0, 4.0),
		Vector3(-26.0, 0.0, -6.0),
	],
}


func _stations() -> Array:
	var out: Array = []
	for spec: Dictionary in game.island.definition.stations:
		out.append({"id": str(spec.get("id", "?")), "at": AdventureContent.vec(spec.get("at", [0, 0, 0]))})
	return out


func _nearest(at: Vector3) -> Dictionary:
	var best := {"id": "", "gap": 1.0e9, "at": Vector3.ZERO}
	for s in _stations():
		var gap: float = Vector2(at.x - s.at.x, at.z - s.at.z).length()
		if gap < float(best.gap):
			best = {"id": s.id, "gap": gap, "at": s.at}
	return best


## Can the child's body stand at this spot? One downward ray for the ground, one
## sphere where her chest would be: a wall, a post or a boulder answers the sphere.
func _fits(at: Vector3) -> Dictionary:
	var space := explorer.get_world_3d().direct_space_state
	var ground_y := float(game.island._ground_at(at.x, at.z))
	var from := Vector3(at.x, ground_y + 1.2, at.z)
	var shape := SphereShape3D.new()
	shape.radius = 0.32
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), from)
	query.collision_mask = 1
	var hits := space.intersect_shape(query, 8)
	var names: Array = []
	for hit in hits:
		var node = hit.get("collider")
		if is_instance_valid(node):
			names.append(str(node.name))
	return {"ground": ground_y, "blocked": hits.size(), "by": names}


## What the chase camera holds when the child stands 3.8 m from the use and
## faces it, the way the 287 stills framed it.
func _frame_of(at: Vector3) -> Dictionary:
	var centre := AdventureContent.vec(game.island.definition.center)
	var away := Vector3(at.x - centre.x, 0.0, at.z - centre.z).normalized()
	var spot := at + away * 3.8
	spot.y = float(game.island._ground_at(spot.x, spot.z)) + 0.12
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = atan2(-(at.x - spot.x), -(at.z - spot.z))
	explorer.look_pitch = -0.06
	await _frames(20)
	var cam := explorer.camera
	var seen: Array = []
	for s in _stations():
		var point: Vector3 = Vector3(s.at.x, float(game.island._ground_at(s.at.x, s.at.z)) + 1.4, s.at.z)
		if cam.is_position_in_frustum(point):
			seen.append("%s@{%.1f}m" % [s.id, cam.global_position.distance_to(point)])
	return {"stand": spot, "cam": cam.global_position, "stations_in_frame": seen, "puff_gap": explorer.global_position.distance_to(at)}


func _zone(id: String) -> void:
	var ok := await _go(id)
	_check(ok, "travel to %s" % id)
	await _seconds(0.6)
	var uses = game.wind_uses
	_check(is_instance_valid(uses), "%s has its wind use" % id)
	if not is_instance_valid(uses):
		return
	var anchor: Vector3 = uses.anchor
	var near := _nearest(anchor)
	print("PLACE288 zone=%s current=(%.2f, %.2f, %.2f) nearest=%s gap=%.2f m" % [id, anchor.x, anchor.y, anchor.z, str(near.id), float(near.gap)])
	var frame := await _frame_of(anchor)
	print("PLACE288 zone=%s current_stand=%s current_cam=%s in_frame=%s" % [id, str(frame.stand), str(frame.cam), str(frame.stations_in_frame)])
	# The approach frame: what a child sees walking up to the use, from the game's
	# own chase camera. It is the picture the placement is judged on.
	await _capture("288-%s-use-approach" % id)
	for cand: Vector3 in CANDIDATES.get(id, []):
		var fit := _fits(cand)
		var spot := Vector3(cand.x, float(fit.ground), cand.z)
		var n := _nearest(spot)
		var f := await _frame_of(spot)
		print("PLACE288 zone=%s cand=(%.1f, %.2f, %.1f) ground=%.2f blocked=%d by=%s nearest=%s gap=%.2f m frame=%s stand=%s puff=%.2f m" % [
			id, spot.x, spot.y, spot.z, float(fit.ground), int(fit.blocked), str(fit.by),
			str(n.id), float(n.gap), str(f.stations_in_frame), str(f.stand), float(f.puff_gap),
		])


func _scenario() -> void:
	while not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
	await _seconds(0.8)
	await _zone("falls")
	await _zone("words")
