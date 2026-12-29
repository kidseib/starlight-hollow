class_name AmbientLife
extends Node3D

## 680: small ambient life for the first two islands the child crosses (Grove
## and Falls). Pure scenery: no physics body, no collision layer, no collider, no
## audio, no gameplay rule, no save key. Two kinds, one MultiMesh each:
##
##   hares  eight round ear-puffs in the grass beside the walk line. They
##          breathe and sway while the child is near; when she steps inside
##          HARE_RADIUS they hop a short way away from her (HARE_HOPS hops), land
##          and stay calm until she backs off past HARE_REARM.
##   flock  six paper birds perched in the grass. When the child steps inside
##          FLOCK_RADIUS the whole flock lifts, flutters above its perch and
##          settles back; then it stays calm until she backs off past
##          FLOCK_REARM.
##
## Both homes sit beside the straight arrival path (spawn -> centre), at least
## PATH_MARGIN off the walk line, outside every scenery exclusion bubble and
## outside every solid prop. Transforms are only rewritten for a cluster the
## child is near or that is mid-burst; far away the tick returns at once. Under
## reduced motion both kinds hold still. Added by island_runtime for ZONES only.

const ZONES := ["grove", "falls"]
## Instances per zone: six hares and four birds. Fewer instances than the
## first draft (8 + 6) because the free ground beside the Falls path is
## small, and the cost rule is to cut instances, not to crowd the path.
## How close the child has to be for an idle sway or a startle.
const HARE_WANT := 6
const BIRD_WANT := 4
const HARE_RADIUS := 3.2
## ... and how far she has to back off before the hares can startle again.
const HARE_REARM := 4.3
const HARE_NEAR := 13.0
const HARE_HOPS := 3
const HARE_HOP_TIME := 0.24
const HARE_HOP_DIST := 0.42
## A hare never wanders farther than this from the spot it was placed on.
const HARE_MAX_LEAVE := 1.25
const HARE_HOP_LIFT := 0.24
const FLOCK_RADIUS := 4.2
const FLOCK_REARM := 5.6
const FLOCK_NEAR := 18.0
const FLOCK_LIFT := 2.3
const FLOCK_CIRCLE := 0.5
const FLOCK_STAGGER := 0.035
const LIFT_TIME := 0.5
const HOVER_TIME := 0.9
const SETTLE_TIME := 0.7
## Nothing is placed closer than this to the straight spawn -> centre line.
const PATH_MARGIN := 2.1
## Minimum horizontal gap between two placed life spots.
const PLACE_GAP := 0.7
## Home candidates in path coordinates: t metres along spawn -> centre, side
## metres to the right (+ is +x at yaw 0). The strip beside the left edge of
## the path, 6.3 to 8.1 m from the arrival spot, is the only ground near the
## walk line that is outside every spawn, station, landmark, quest-target,
## quest-item, secret and friend bubble in both zones. Hares fill the grid
## nearest the path first; the flock rings a centre 5 m out on the same side.
## From the arrival spot (t = 0) both clusters are more than 6 m away (far);
## from the far walking stand (t = 3.6) the nearest hare is > HARE_RADIUS and
## the flock centre > FLOCK_RADIUS (far); from the near stand (t = 8.1, side
## -1.0, on the path) both are inside their radii (near).
const HARE_TS := [5.8, 6.4, 7.0, 7.6, 8.2]
const HARE_LATS := [-3.6, -4.4, -5.2, -5.8]
const FLOCK_AT := Vector2(7.6, -2.8)
const FLOCK_OFFSETS := [
	Vector2(0.0, 0.0), Vector2(0.0, 0.75), Vector2(0.0, -0.75),
	Vector2(0.7, 0.35), Vector2(0.7, -0.35), Vector2(-0.7, 0.35), Vector2(-0.7, -0.35),
	Vector2(0.9, 0.9), Vector2(-0.9, -0.9), Vector2(0.9, -0.9), Vector2(-0.9, 0.9),
	Vector2(1.1, 0.3), Vector2(1.1, -0.3), Vector2(0.4, 0.75), Vector2(0.4, -0.75),
	Vector2(1.5, 0.2), Vector2(1.5, -0.2), Vector2(0.8, 1.05), Vector2(0.8, -1.05),
	Vector2(-0.6, -0.4), Vector2(-0.6, 0.4), Vector2(0.2, -0.55), Vector2(0.9, -0.6),
	Vector2(-1.1, -0.45), Vector2(0.6, 0.6), Vector2(-0.4, 0.55), Vector2(1.2, 0.55),
	Vector2(0.0, 1.4), Vector2(0.0, -1.4), Vector2(1.3, 0.0), Vector2(-1.3, 0.0),
]
const BIRD_PERCH := 0.14
## The landmark camera bubble (12 m) keeps tall scenery away from the landmark;
## it is not a ground-life rule, so life beside the path is allowed inside it.
const LANDMARK_BUBBLE := 11.9

var zone_id := ""
var definition: Dictionary
## Off switch for a probe or a control sample: tick does nothing when false.
var enabled := true
var _built := false
var _time := 0.0
var _spawn := Vector3.ZERO
var _center := Vector3.ZERO
var _dir := Vector3.FORWARD
var _side := Vector3.RIGHT
var _exclusions: Array[Vector4] = []

var _hares_node: MultiMeshInstance3D
var _flock_node: MultiMeshInstance3D
var _hare_home: Array[Vector3] = []
var _hare_pos: Array[Vector3] = []
var _hare_from: Array[Vector3] = []
var _hare_to: Array[Vector3] = []
var _hare_yaw: Array[float] = []
var _hare_burst := -1.0
var _hare_armed := true
var _bird_home: Array[Vector3] = []
var _bird_yaw: Array[float] = []
var _bird_burst := -1.0
var _flock_armed := true
var _flock_at := Vector3.ZERO
var _rest_done := false


func setup(zone: String, data: Dictionary, exclusions: Array[Vector4]) -> void:
	zone_id = zone
	definition = data
	_exclusions = exclusions


func _ready() -> void:
	if not ZONES.has(zone_id):
		return
	# Terrain collision is registered at the end of the physics frame, so the
	# height probes only see the imported ground after it has run.
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	_build()


# --- placement ---------------------------------------------------------------


func _to_world(t: float, lat: float) -> Vector3:
	var p := _spawn + _dir * t + _side * lat
	p.y = 0.0
	return p


func _in_bubble(at: Vector3, pad: float) -> bool:
	for area in _exclusions:
		if area.z >= LANDMARK_BUBBLE:
			continue
		if Vector2(at.x - area.x, at.z - area.y).length() < area.z + pad:
			return true
	return false


## True when any solid prop (anything that is not the terrain) stands where the
## life would be placed.
func _cluttered(at: Vector3) -> bool:
	var world := get_world_3d()
	if world == null:
		return false
	var space := world.direct_space_state
	if space == null:
		return false
	var shape := SphereShape3D.new()
	shape.radius = 0.45
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis(), at + Vector3(0.0, 0.45, 0.0))
	query.collision_mask = 1 | 4
	query.collide_with_bodies = true
	query.collide_with_areas = false
	for hit: Dictionary in space.intersect_shape(query, 8):
		var collider := hit.get("collider") as Node
		if collider != null and not GroundProbe.is_ground(collider):
			return true
	return false


func _near_taken(at: Vector3, taken: Array[Vector3]) -> bool:
	for other in taken:
		if Vector2(at.x - other.x, at.z - other.z).length() < PLACE_GAP:
			return true
	return false


func _free_spot(t: float, lat: float, taken: Array[Vector3]) -> Vector3:
	var why := ""
	for attempt in 8:
		var shift := Vector2.ZERO
		match attempt:
			1: shift = Vector2(0.6, 0.0)
			2: shift = Vector2(1.2, 0.0)
			3: shift = Vector2(1.8, 0.0)
			4: shift = Vector2(0.3, 0.45)
			5: shift = Vector2(0.9, 0.45)
			6: shift = Vector2(0.3, -0.45)
			7: shift = Vector2(1.5, -0.45)
		var next_lat := lat + shift.y
		if absf(next_lat) < PATH_MARGIN:
			why = "margin"
			continue
		var flat := _to_world(t + shift.x, next_lat)
		var y := GroundProbe.height(self, flat.x, flat.z, INF)
		if y == INF or y < -30.0 or y > 30.0:
			why = "ground"
			continue
		var at := Vector3(flat.x, y, flat.z)
		if _in_bubble(at, 0.5):
			why = "bubble"
			continue
		if _cluttered(at):
			why = "clutter"
			continue
		if _near_taken(at, taken):
			why = "taken"
			continue
		return at
	print("AMBIENT680_SKIP zone=%s t=%.1f lat=%.1f why=%s at=(%.1f, %.1f)" % [zone_id, t, lat, why, _to_world(t, lat).x, _to_world(t, lat).z])
	return Vector3(INF, INF, INF)


func _home_yaw(i: int) -> float:
	var seed := float(abs(zone_id.hash()) % 97) * 0.13
	return fposmod(seed + float(i) * 2.399, TAU) - PI


func _build() -> void:
	_spawn = AdventureContent.vec(definition.spawn)
	_center = AdventureContent.vec(definition.center)
	var flat := _center - _spawn
	flat.y = 0.0
	if flat.length_squared() < 0.01:
		flat = Vector3.FORWARD
	_dir = flat.normalized()
	_side = Vector3(-_dir.z, 0.0, _dir.x)
	var colours := _zone_colours()
	var taken: Array[Vector3] = []
	_place_hares(taken, colours)
	_place_flock(taken, colours)
	_built = true
	print("AMBIENT680 zone=%s hares=%d birds=%d draw_nodes=%d" % [
		zone_id, _hare_home.size(), _bird_home.size(),
		(1 if _hares_node != null else 0) + (1 if _flock_node != null else 0),
	])


func _zone_colours() -> Dictionary:
	var palette: Dictionary = definition.get("palette", {})
	var leaf := AdventureContent.color(int(palette.get("leaf", 0x86b06a)))
	var accent := AdventureContent.color(int(palette.get("accent", 0xffd27a)))
	return {
		"hare": Color("#fff0cf").lerp(leaf, 0.12),
		"tail": accent.lerp(Color("#fff7ea"), 0.55),
		"ink": Color("#23243a"),
		"bird": Color("#fffaf0"),
		"wing": leaf.lerp(accent, 0.30).darkened(0.10),
		"beak": Color("#ffb347"),
	}


func _life_material() -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.vertex_color_is_srgb = true
	surface.roughness = 0.86
	surface.metallic_specular = 0.05
	surface.rim_enabled = true
	surface.rim = 0.10
	surface.rim_tint = 0.40
	return surface


func _place_hares(taken: Array[Vector3], colours: Dictionary) -> void:
	var homes: Array[Vector3] = []
	for lat: float in HARE_LATS:
		for t: float in HARE_TS:
			if homes.size() >= HARE_WANT:
				break
			var at := _free_spot(t, lat, taken)
			if at == Vector3(INF, INF, INF):
				continue
			taken.append(at)
			homes.append(at)
	if homes.is_empty():
		return
	var mesh := _hare_mesh(colours)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = homes.size()
	multi.visible_instance_count = homes.size()
	var low := homes[0]
	var high := homes[0]
	for i in homes.size():
		var yaw := _home_yaw(i)
		_hare_home.append(homes[i])
		_hare_pos.append(homes[i])
		_hare_from.append(homes[i])
		_hare_to.append(homes[i])
		_hare_yaw.append(yaw)
		multi.set_instance_transform(i, Transform3D(Basis(Vector3.UP, yaw), homes[i]))
		low = low.min(homes[i])
		high = high.max(homes[i])
	_hares_node = MultiMeshInstance3D.new()
	_hares_node.name = "AmbientHares"
	_hares_node.multimesh = multi
	_hares_node.material_override = _life_material()
	_hares_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_hares_node.custom_aabb = AABB(low - Vector3(2.5, 1.0, 2.5), (high - low) + Vector3(5.0, 3.0, 5.0))
	add_child(_hares_node)


func _place_flock(taken: Array[Vector3], colours: Dictionary) -> void:
	var homes: Array[Vector3] = []
	for offset: Vector2 in FLOCK_OFFSETS:
		if homes.size() >= BIRD_WANT:
			break
		var at := _free_spot(FLOCK_AT.x + offset.x, FLOCK_AT.y + offset.y, taken)
		if at == Vector3(INF, INF, INF):
			continue
		taken.append(at)
		homes.append(at + Vector3.UP * BIRD_PERCH)
	if homes.is_empty():
		return
	var sum := Vector3.ZERO
	for home in homes:
		sum += home
	_flock_at = sum / float(homes.size())
	var mesh := _bird_mesh(colours)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = homes.size()
	multi.visible_instance_count = homes.size()
	for i in homes.size():
		var yaw := _home_yaw(i + 20)
		_bird_home.append(homes[i])
		_bird_yaw.append(yaw)
		multi.set_instance_transform(i, _bird_rest(i))
	_flock_node = MultiMeshInstance3D.new()
	_flock_node.name = "AmbientFlock"
	_flock_node.multimesh = multi
	_flock_node.material_override = _life_material()
	_flock_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_flock_node.custom_aabb = AABB(_flock_at - Vector3(4.0, 1.0, 4.0), Vector3(8.0, FLOCK_LIFT + 3.0, 8.0))
	add_child(_flock_node)


# --- animation ---------------------------------------------------------------


func tick(delta: float, explorer: Explorer) -> void:
	if not enabled or not _built or explorer == null:
		return
	var child := explorer.global_position
	if explorer.reduced_motion:
		if not _rest_done:
			_rest_all()
		return
	_rest_done = false
	_time += delta
	_tick_hares(delta, child)
	_tick_flock(delta, child)


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _tick_hares(delta: float, child: Vector3) -> void:
	var n := _hare_home.size()
	if n == 0:
		return
	if _hare_burst >= 0.0:
		_hare_burst += delta
		var total := float(HARE_HOPS) * HARE_HOP_TIME
		for i in n:
			_pose_hare(i, _hare_burst)
		if _hare_burst >= total:
			for i in n:
				_hare_pos[i] = _hare_to[i]
				_write_hare_rest(i)
			_hare_burst = -1.0
		return
	var closest := INF
	for i in n:
		closest = minf(closest, _flat_dist(child, _hare_pos[i]))
	if not _hare_armed:
		if closest > HARE_REARM:
			_hare_armed = true
		return
	if closest <= HARE_RADIUS:
		_start_hare_burst(child)
		return
	if closest <= HARE_NEAR:
		var multi := _hares_node.multimesh
		for i in n:
			if _flat_dist(child, _hare_pos[i]) <= HARE_NEAR:
				var breathe := 1.0 + 0.045 * sin(_time * 1.9 + float(i) * 1.7)
				var bob := maxf(0.0, sin(_time * 0.9 + float(i) * 2.3)) * 0.015
				var yaw := _hare_yaw[i] + 0.10 * sin(_time * 0.7 + float(i) * 1.1)
				multi.set_instance_transform(i, Transform3D(
					Basis(Vector3.UP, yaw).scaled(Vector3(1.0, breathe, 1.0)),
					_hare_pos[i] + Vector3.UP * bob))


func _start_hare_burst(child: Vector3) -> void:
	_hare_burst = 0.0
	_hare_armed = false
	for i in _hare_home.size():
		var away := _hare_pos[i] - child
		away.y = 0.0
		if away.length_squared() < 0.0001:
			away = _side
		away = away.normalized()
		var from_home := Vector2(_hare_pos[i].x - _hare_home[i].x, _hare_pos[i].z - _hare_home[i].z).length()
		var step := clampf(HARE_MAX_LEAVE - from_home, 0.0, float(HARE_HOPS) * HARE_HOP_DIST)
		_hare_from[i] = _hare_pos[i]
		_hare_yaw[i] = atan2(away.x, away.z)
		var x := _hare_pos[i].x + away.x * step
		var z := _hare_pos[i].z + away.z * step
		var y := GroundProbe.height(self, x, z, _hare_pos[i].y)
		if y == INF:
			y = _hare_pos[i].y
		_hare_to[i] = Vector3(x, y, z)


func _pose_hare(i: int, burst: float) -> void:
	var total := float(HARE_HOPS) * HARE_HOP_TIME
	var b := clampf(burst, 0.0, total)
	var hop := int(minf(floor(b / HARE_HOP_TIME), float(HARE_HOPS - 1)))
	var f := clampf(b / HARE_HOP_TIME - float(hop), 0.0, 1.0)
	var k := (float(hop) + f) / float(HARE_HOPS)
	var base := _hare_from[i].lerp(_hare_to[i], k)
	var lift := sin(PI * f) * HARE_HOP_LIFT
	var stretch := 1.0 + 0.10 * sin(PI * f)
	_hares_node.multimesh.set_instance_transform(i, Transform3D(
		Basis(Vector3.UP, _hare_yaw[i]).scaled(Vector3(1.0, stretch, 1.0)),
		base + Vector3.UP * lift))


func _write_hare_rest(i: int) -> void:
	_hares_node.multimesh.set_instance_transform(i, Transform3D(
		Basis(Vector3.UP, _hare_yaw[i]), _hare_pos[i]))


func _bird_rest(i: int) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, _bird_yaw[i]).scaled(Vector3(0.5, 1.0, 1.0)), _bird_home[i])


func _tick_flock(delta: float, child: Vector3) -> void:
	var n := _bird_home.size()
	if n == 0:
		return
	if _bird_burst >= 0.0:
		_bird_burst += delta
		for i in n:
			_pose_bird(i, _bird_burst - float(i) * FLOCK_STAGGER)
		if _bird_burst >= LIFT_TIME + HOVER_TIME + SETTLE_TIME + float(n) * FLOCK_STAGGER:
			for i in n:
				_flock_node.multimesh.set_instance_transform(i, _bird_rest(i))
			_bird_burst = -1.0
		return
	var close := _flat_dist(child, _flock_at)
	if not _flock_armed:
		if close > FLOCK_REARM:
			_flock_armed = true
		return
	if close <= FLOCK_RADIUS:
		_bird_burst = 0.0
		_flock_armed = false
		return
	if close <= FLOCK_NEAR:
		var multi := _flock_node.multimesh
		for i in n:
			if _flat_dist(child, _bird_home[i]) <= FLOCK_NEAR:
				var yaw := _bird_yaw[i] + 0.22 * sin(_time * 0.6 + float(i) * 1.3)
				var dip := maxf(0.0, sin(_time * 1.6 + float(i) * 2.1)) * 0.018
				multi.set_instance_transform(i, Transform3D(
					Basis(Vector3.UP, yaw).scaled(Vector3(0.5, 1.0, 1.0)),
					_bird_home[i] - Vector3.UP * dip))


func _pose_bird(i: int, b: float) -> void:
	var n := _bird_home.size()
	var home := _bird_home[i]
	if b <= 0.0:
		_flock_node.multimesh.set_instance_transform(i, _bird_rest(i))
		return
	var angle := float(i) * TAU / float(n) + _time * 2.2
	var air := _flock_at + Vector3.UP * (FLOCK_LIFT + 0.10 * sin(_time * 5.0 + float(i) * 1.1)) \
		+ Vector3(cos(angle), 0.0, sin(angle)) * FLOCK_CIRCLE
	var pos := home
	var yaw := _bird_yaw[i]
	var spread := 0.5
	if b < LIFT_TIME:
		var k := clampf(b / LIFT_TIME, 0.0, 1.0)
		var ease := 1.0 - (1.0 - k) * (1.0 - k)
		pos = home.lerp(air, ease)
		yaw = lerp_angle(_bird_yaw[i], -angle, ease)
		spread = lerpf(0.5, 1.0, ease)
	elif b < LIFT_TIME + HOVER_TIME:
		pos = air
		yaw = -angle
		spread = 1.0
	else:
		var k2 := clampf((b - LIFT_TIME - HOVER_TIME) / SETTLE_TIME, 0.0, 1.0)
		pos = air.lerp(home, k2 * k2)
		yaw = lerp_angle(-angle, _bird_yaw[i], k2)
		spread = lerpf(1.0, 0.5, k2)
	var sx := spread
	if spread > 0.51:
		sx = spread * (0.68 + 0.32 * absf(sin(_time * 24.0 + float(i) * 1.9)))
	_flock_node.multimesh.set_instance_transform(i, Transform3D(
		Basis(Vector3.UP, yaw).scaled(Vector3(sx, 1.0, 1.0)), pos))


## Reduced motion: every hare and bird goes back to its resting pose and holds.
func _rest_all() -> void:
	_rest_done = true
	if _hares_node != null:
		for i in _hare_home.size():
			_write_hare_rest(i)
	if _flock_node != null:
		for i in _bird_home.size():
			_flock_node.multimesh.set_instance_transform(i, _bird_rest(i))
	_hare_burst = -1.0
	_bird_burst = -1.0


# --- probe API ---------------------------------------------------------------


func is_reacting() -> bool:
	return _hare_burst >= 0.0 or _bird_burst >= 0.0


func hare_reacting() -> bool:
	return _hare_burst >= 0.0


func flock_reacting() -> bool:
	return _bird_burst >= 0.0


func hare_count() -> int:
	return _hare_home.size()


func bird_count() -> int:
	return _bird_home.size()


func get_hare_home(i: int) -> Vector3:
	return _hare_home[i]


func get_hare_pos(i: int) -> Vector3:
	return _hares_node.multimesh.get_instance_transform(i).origin


func get_bird_home(i: int) -> Vector3:
	return _bird_home[i]


func get_bird_pos(i: int) -> Vector3:
	return _flock_node.multimesh.get_instance_transform(i).origin


func get_hares_multimesh() -> MultiMeshInstance3D:
	return _hares_node


func get_flock_multimesh() -> MultiMeshInstance3D:
	return _flock_node


func flock_centre() -> Vector3:
	return _flock_at


# --- meshes ------------------------------------------------------------------


func _on_ball(centre: Vector3, radii: Vector3, a: float, b: float) -> Vector3:
	return centre + Vector3(cos(a) * cos(b) * radii.x, sin(a) * radii.y, cos(a) * sin(b) * radii.z)


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, centre: Vector3, radii: Vector3, colour: Color) -> void:
	for p: Vector3 in [a, b, c]:
		var n := Vector3((p.x - centre.x) / (radii.x * radii.x), (p.y - centre.y) / (radii.y * radii.y), (p.z - centre.z) / (radii.z * radii.z)).normalized()
		st.set_color(colour)
		st.set_normal(n)
		st.add_vertex(p)


func _ellipsoid(st: SurfaceTool, centre: Vector3, radii: Vector3, colour: Color, segs := 8, rings := 5) -> void:
	for r in rings:
		var a0 := -PI * 0.5 + PI * float(r) / float(rings)
		var a1 := -PI * 0.5 + PI * float(r + 1) / float(rings)
		for s in segs:
			var b0 := TAU * float(s) / float(segs)
			var b1 := TAU * float(s + 1) / float(segs)
			var p00 := _on_ball(centre, radii, a0, b0)
			var p01 := _on_ball(centre, radii, a0, b1)
			var p10 := _on_ball(centre, radii, a1, b0)
			var p11 := _on_ball(centre, radii, a1, b1)
			_tri(st, p00, p10, p11, centre, radii, colour)
			_tri(st, p00, p11, p01, centre, radii, colour)


## A round ear-puff, origin at the feet: body, two upright ears, tail and eyes.
func _hare_mesh(colours: Dictionary) -> ArrayMesh:
	var body_col: Color = colours.hare
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ellipsoid(st, Vector3(0.0, 0.21, 0.0), Vector3(0.21, 0.21, 0.22), body_col)
	_ellipsoid(st, Vector3(-0.09, 0.48, 0.02), Vector3(0.055, 0.17, 0.05), body_col, 6, 4)
	_ellipsoid(st, Vector3(0.09, 0.48, 0.02), Vector3(0.055, 0.17, 0.05), body_col, 6, 4)
	_ellipsoid(st, Vector3(0.0, 0.22, -0.23), Vector3(0.095, 0.095, 0.09), colours.tail, 6, 4)
	_ellipsoid(st, Vector3(-0.105, 0.275, 0.185), Vector3(0.034, 0.04, 0.026), colours.ink, 6, 4)
	_ellipsoid(st, Vector3(0.105, 0.275, 0.185), Vector3(0.034, 0.04, 0.026), colours.ink, 6, 4)
	_ellipsoid(st, Vector3(0.0, 0.215, 0.22), Vector3(0.028, 0.022, 0.022), colours.beak, 6, 4)
	return st.commit()


## A folded paper bird, origin at the body centre, looking along +z. The wings
## are the widest part; scaling the instance on x folds and flaps them.
func _bird_mesh(colours: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ellipsoid(st, Vector3(0.0, 0.0, 0.0), Vector3(0.085, 0.078, 0.175), colours.bird)
	_ellipsoid(st, Vector3(0.0, 0.055, 0.165), Vector3(0.06, 0.06, 0.066), colours.bird, 7, 4)
	_ellipsoid(st, Vector3(0.0, 0.048, 0.23), Vector3(0.026, 0.022, 0.038), colours.beak, 6, 4)
	_ellipsoid(st, Vector3(-0.23, 0.03, -0.01), Vector3(0.23, 0.025, 0.105), colours.wing)
	_ellipsoid(st, Vector3(0.23, 0.03, -0.01), Vector3(0.23, 0.025, 0.105), colours.wing)
	_ellipsoid(st, Vector3(0.0, 0.025, -0.21), Vector3(0.065, 0.022, 0.11), colours.wing, 6, 4)
	_ellipsoid(st, Vector3(-0.04, 0.075, 0.205), Vector3(0.014, 0.015, 0.013), colours.ink, 5, 3)
	_ellipsoid(st, Vector3(0.04, 0.075, 0.205), Vector3(0.014, 0.015, 0.013), colours.ink, 5, 3)
	return st.commit()
