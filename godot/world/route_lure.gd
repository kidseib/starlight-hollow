class_name MeadowRouteLure
extends Node3D

## The Meadow's "go somewhere" prop, and the one thing on the way that answers
## a child's movement.
##
## A child standing at spawn had no reason to walk: the Grove arch was a field
## away, behind grass, at the same brightness as everything else. This node
## builds four cheap, readable things along the real route:
##
##   1. a worn path — flat pale discs where feet would wear the grass, spaced so
##      each one is in view before the next one is reached, at child eye height;
##   2. one low stone edge on a single side every third step, so the path has a
##      direction instead of looking like scattered decoration;
##   3. a tall beacon at the arch itself, a warm light on a pole that breathes
##      slowly, high enough to be seen over the treeline from spawn;
##   4. the run: an ember over every disc, dim until the child's own feet pass
##      within arm's reach of it. Each disc wakes with a rising note and stays
##      warm; the whole line lit sends a ring of light up the beacon and a chord
##      across the meadow. Nothing is pressed, counted or kept. After ten seconds
##      the line dims and a child can run it again, which is the point of it.
##
## Everything is built at boot, so the first draw of the beacon and the path is
## inside the veil. No save keys, no new input, no new systems.

const PATH_RADIUS := 0.95
const PATH_STEP := 3.2
const BEACON_HEIGHT := 11.0
# 625: the beacon pole stands 1.3 m behind the gate plane (through the gate,
# on the far side of the name plate) so it no longer reads as a mast line
# between "Letter" and "leaf" on the Grove plate in the 170-06 boot view. The
# raised orb and halo still rise above the plate top from the meadow.
const BEACON_BEHIND := 1.3
const VISTA_RADIUS := 7.0
const VISTA_FOV := 76.0
const VISTA_TIME := 1.2
const VISTA_HOLD := 12.0
const BEAT_RADIUS := 2.4
const BEAT_IDLE := 12.0
const BEAT_HOLD := 10.0
const WANT_FLY := 2.6
const WANT_RISE := 3.8
const WANT_BEYOND := 5.5

const EMBER_DIM := Color(0.55, 0.40, 0.18)
const EMBER_LIT := Color(1.0, 0.95, 0.66)

var game
var arch := Vector3.ZERO
var spawn := Vector3.ZERO
var crest := Vector3.ZERO
var path_points: Array[Vector3] = []
var path_root: Node3D
var beacon_light: OmniLight3D
var beacon_orb: MeshInstance3D
var beacon_halo: MeshInstance3D
var vista_done := false
var breathe := 0.0

# The run. `lit` is per disc, `pops` is the brief swell of a just-woken ember.
var discs: Array[MeshInstance3D] = []
var embers: MultiMeshInstance3D
var ember_multi: MultiMesh
var ember_at: Array[Vector3] = []
var lit: Array[bool] = []
var pops: Array[float] = []
var lit_count := 0
var beat_idle := 0.0
var beat_hold := 0.0
var runs_done := 0
var worn: StandardMaterial3D
var worn_lit: StandardMaterial3D
var flare := 0.0
var peak_wake := 0.0
var bob_clock := 0.0
var wake_ring: MeshInstance3D
var wake_t := -1.0
var wake_from := Vector3.ZERO

# The want. When the line finishes, a light leaves the beacon and lands on the
# Grove side of the gate: the next place to go, visible from where the child is.
var want_mote: MeshInstance3D
var want_halo: MeshInstance3D
var want_beam: MeshInstance3D
var want_light: OmniLight3D
var want_on := false
var want_t := 0.0
var want_clock := 0.0
var want_told := false
var want_from := Vector3.ZERO
var want_to := Vector3.ZERO
var gate_yaw := 0.0


func setup(owner_game, arch_point: Vector3, spawn_point: Vector3, gate_facing := 0.0) -> void:
	game = owner_game
	arch = arch_point
	spawn = spawn_point
	gate_yaw = gate_facing


func _ready() -> void:
	# The crest is where the walk actually opens; the run is the path itself.
	_choose_route()
	_build_beacon()
	_build_want()
	_choose_crest()
	_build_path()
	_build_embers()
	_build_wake_ring()


## The path a child can see: one continuous line of worn discs from the spawn
## to the arch, sampled at eye height so the probe can ask whether the beacon is
## visible from each step of it. The line is the drawing; nothing else decides it.
func _choose_route() -> void:
	# A straight line from the spawn to the arch crosses the pond, and the pond's
	# rim is solid: a child walking the worn discs used to be stopped in the
	# water. The line bends east of the pond, then south-west to the arch.
	var line := PackedVector2Array([
		Vector2(spawn.x, spawn.z),
		Vector2(-6.0, 18.0),
		Vector2(-5.0, 6.0),
		Vector2(-11.0, -2.0),
		Vector2(arch.x, arch.z),
	])
	var total := 0.0
	for i in line.size() - 1:
		total += line[i].distance_to(line[i + 1])
	var count := int(maxf(6.0, total / PATH_STEP))
	for i in count + 1:
		var at := _sample_line(line, total * float(i) / float(count))
		path_points.append(Vector3(at.x, _ground(at.x, at.y), at.y))
	print("ROUTE_LURE points=%d span=%.1f" % [path_points.size(), total])


func _sample_line(line: PackedVector2Array, distance: float) -> Vector2:
	var left := distance
	for i in line.size() - 1:
		var seg := line[i].distance_to(line[i + 1])
		if left <= seg:
			return line[i].lerp(line[i + 1], left / maxf(seg, 0.001))
		left -= seg
	return line[line.size() - 1]


## The crest is where the walk actually opens. A vertical sky check is not
## enough: the canopy can be open overhead and still wall the view forward. So
## the test is the view itself: a fan of rays through the upper half of where a
## child looks, at the beacon's bearing, and the share that reaches past 20 m.
## The highest late point that clears half the fan wins. If none does, the walk
## keeps its highest ground and the beat is only the lens, which is reported.
## 625: where the beacon stands: at the gate, BEACON_BEHIND metres through it.
func _beacon_base() -> Vector3:
	var behind := Vector3(-sin(gate_yaw), 0.0, -cos(gate_yaw)).normalized()
	var p: Vector3 = arch + behind * BEACON_BEHIND
	return Vector3(p.x, _ground(p.x, p.z), p.z)


func _choose_crest() -> void:
	var orb := _beacon_base() + Vector3.UP * BEACON_HEIGHT
	var from := int(path_points.size() * 0.55)
	var to := int(path_points.size() * 0.92)
	var best := Vector3.ZERO
	var best_y := -1000.0
	var best_share := 0.0
	for i in range(from, to):
		var eye: Vector3 = path_points[i] + Vector3.UP * 1.6
		if not _clear(eye, orb):
			continue
		var share := _view_share(eye, orb)
		if share < 0.5:
			continue
		if path_points[i].y > best_y:
			best_y = path_points[i].y
			best = path_points[i]
			best_share = share
	if best != Vector3.ZERO:
		crest = best
		print("ROUTE_LURE crest=%s view=%.2f" % [str(crest.round()), best_share])
		return
	crest = _highest_on_path()
	print("ROUTE_LURE crest=%s fallback (no open rise)" % [str(crest.round())])


## Share of seven rays across the upper half of the child's forward view that
## reach past 20 m or leave the world. Mirrors the probe's frame measurement.
func _view_share(eye: Vector3, orb: Vector3) -> float:
	var flat := Vector2(orb.x - eye.x, orb.z - eye.z).normalized()
	var space := get_world_3d().direct_space_state
	var open := 0
	var total := 0
	for side in [-1.0, -0.66, -0.33, 0.0, 0.33, 0.66, 1.0]:
		var dir := Vector3(flat.x, 0.0, flat.y).rotated(Vector3.UP, side * 0.55)
		for lift in [0.0, 0.28, 0.5]:
			var to: Vector3 = eye + (dir + Vector3.UP * float(lift)).normalized() * 22.0
			var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(eye, to, 1))
			total += 1
			if hit.is_empty() or eye.distance_to(hit.position) > 20.0:
				open += 1
	return float(open) / float(total)


func _clear(from: Vector3, to: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(from, to, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _highest_on_path() -> Vector3:
	var best := path_points[int(path_points.size() * 0.5)]
	var best_y := -1000.0
	var from := int(path_points.size() * 0.35)
	var to := int(path_points.size() * 0.78)
	for i in range(from, to):
		var p: Vector3 = path_points[i]
		if p.y > best_y:
			best_y = p.y
			best = p
	return best


func _build_path() -> void:
	path_root = Node3D.new()
	path_root.name = "WornPath"
	add_child(path_root)
	worn = Scenery.material(Color("#cdbb84"), 0.0)
	worn_lit = Scenery.material(Color("#ffb648"), 2.0)
	var stone := Scenery.material(Color("#9a9484"), 0.0)
	var count := maxi(1, path_points.size() - 1)
	lit.resize(count)
	pops.resize(count)
	for i in count:
		var flat := Vector2(path_points[i].x, path_points[i].z)
		var t := float(i) / float(maxi(1, count - 1))
		var y := _ground(flat.x, flat.y)
		var disc := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = PATH_RADIUS * (0.72 + 0.28 * (1.0 - absf(t - 0.5) * 2.0))
		mesh.bottom_radius = mesh.top_radius
		mesh.height = 0.035
		mesh.radial_segments = 10
		disc.mesh = mesh
		disc.material_override = worn
		disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		disc.position = Vector3(flat.x, y + 0.05, flat.y)
		path_root.add_child(disc)
		discs.append(disc)
		lit[i] = false
		pops[i] = 0.0
		# A stone on the downhill side every third step reads as an edge, not a
		# scattering: the path has a direction because the stones only sit on one.
		if i % 3 == 1 and i + 1 < count:
			var ahead := path_points[i + 1] - path_points[i]
			var side := Vector2(-ahead.z, ahead.x).normalized() * (PATH_RADIUS + 0.65)
			var st := Vector3(flat.x + side.x, 0.0, flat.y + side.y)
			st.y = _ground(st.x, st.z) + 0.12
			var rock := Scenery.orb(path_root, 0.22, st, stone)
			rock.scale = Vector3(1.0, 0.62, 1.0)
			rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## One draw call for the whole train of embers. A child sees the line of dim
## gold above the discs from the spawn, which is what makes the run findable
## without a prompt; the colour of an instance is the whole lit/unlit state.
func _build_embers() -> void:
	ember_multi = MultiMesh.new()
	ember_multi.transform_format = MultiMesh.TRANSFORM_3D
	ember_multi.use_colors = true
	var mesh := SphereMesh.new()
	mesh.radius = 0.22
	mesh.height = 0.44
	mesh.radial_segments = 8
	mesh.rings = 4
	ember_multi.mesh = mesh
	ember_multi.instance_count = maxi(1, path_points.size() - 1)
	for i in path_points.size() - 1:
		ember_at.append(path_points[i] + Vector3.UP * 0.78)
		ember_multi.set_instance_transform(i, Transform3D(Basis(), ember_at[i]))
		ember_multi.set_instance_color(i, EMBER_DIM)
	embers = MultiMeshInstance3D.new()
	embers.name = "RouteEmbers"
	embers.multimesh = ember_multi
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	embers.material_override = mat
	add_child(embers)


func _build_beacon() -> void:
	var base := _beacon_base()
	var y := base.y
	var wood := Scenery.material(Color("#6b4a34"))
	var brass := Scenery.material(Color("#a67c46"), 0.05)
	Scenery.column(self, 0.14, BEACON_HEIGHT, Vector3(base.x, y + BEACON_HEIGHT * 0.5, base.z), wood, 7)
	Scenery.column(self, 0.10, 0.55, Vector3(base.x, y + 0.30, base.z), brass, 8)
	beacon_orb = Scenery.orb(self, 0.55, Vector3(base.x, y + BEACON_HEIGHT, base.z), Scenery.material(Color("#ffd98b"), 1.4))
	beacon_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A slow halo ring around it, built visible so its pipeline is warm; the ring
	# is what a child sees over the trees, because a bright dot alone reads as a
	# star.
	beacon_halo = Scenery.ring(self, 0.95, 0.06, Vector3(base.x, y + BEACON_HEIGHT, base.z), Scenery.material(Color("#ffe7aa"), 1.8))
	beacon_halo.rotation.x = PI * 0.5
	beacon_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beacon_light = OmniLight3D.new()
	beacon_light.light_color = Color("#ffd489")
	beacon_light.light_energy = 1.1
	beacon_light.omni_range = 10.0
	beacon_light.shadow_enabled = false
	beacon_light.position = Vector3(base.x, y + BEACON_HEIGHT - 0.2, base.z)
	add_child(beacon_light)


## The answer to a completed run: one ring climbs the post. It is built hidden
## and reused, so a second run costs no allocation and no draw until it wakes.
func _build_wake_ring() -> void:
	wake_ring = Scenery.ring(self, 0.62, 0.09, Vector3.ZERO, Scenery.material(Color("#fff0b8"), 2.2))
	wake_ring.rotation.x = PI * 0.5
	wake_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	wake_ring.visible = false


func _process(delta: float) -> void:
	breathe += delta
	var pulse := 0.5 + 0.5 * sin(breathe * 1.1)
	if is_instance_valid(beacon_light):
		beacon_light.light_energy = 0.9 + pulse * 0.5 + flare * 1.4
		if flare > 0.0:
			peak_wake = maxf(peak_wake, beacon_light.light_energy)
	if is_instance_valid(beacon_orb):
		var warm := beacon_orb.material_override as StandardMaterial3D
		if warm != null:
			warm.emission_energy_multiplier = 1.2 + pulse * 0.5 + flare * 1.3
	if is_instance_valid(beacon_halo):
		beacon_halo.scale = Vector3.ONE * (1.0 + flare * 0.5)
	if flare > 0.0:
		flare = maxf(0.0, flare - delta * 0.55)
	_animate_wake(delta)
	_mind_the_run(delta)
	_mind_the_want(delta)
	_mind_the_vista()


func _animate_wake(delta: float) -> void:
	if wake_t < 0.0:
		return
	wake_t += delta
	var t := clampf(wake_t / 1.1, 0.0, 1.0)
	wake_ring.visible = true
	wake_ring.position = wake_from + Vector3.UP * (0.9 + t * (BEACON_HEIGHT - 1.0))
	wake_ring.scale = Vector3.ONE * (1.6 - t * 1.2)
	if t >= 1.0:
		wake_t = -1.0
		wake_ring.visible = false


## The run: feet only. A disc wakes when the child's body comes within arm's
## reach of it, in any order, with a note that climbs as the line fills. There
## is no wrong disc and no way to fail: the path cannot be broken, only left
## half-warm until it dims on its own.
func _mind_the_run(delta: float) -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.explorer):
		return
	if not game.explorer.active or lit.is_empty():
		return
	var at: Vector3 = game.explorer.global_position
	var touched := false
	for i in lit.size():
		if lit[i]:
			continue
		var flat := Vector2(at.x - path_points[i].x, at.z - path_points[i].z).length()
		if flat <= BEAT_RADIUS and absf(at.y - path_points[i].y) < 2.6:
			_light_disc(i)
			touched = true
	beat_idle = 0.0 if touched else beat_idle + delta
	if lit_count > 0 and beat_idle > BEAT_IDLE:
		_reset_run()
	if beat_hold > 0.0:
		beat_hold -= delta
		if beat_hold <= 0.0:
			_reset_run()
	# The swell of a just-woken ember, and a slow bob so the train reads as alive
	# from across the meadow. Reduced motion keeps every ember still.
	var still: bool = game.explorer.get("reduced_motion") == true
	# The bob only needs to be smooth, not per-frame: ten writes a second keeps
	# the train alive and keeps eighteen transforms off every Meadow frame.
	bob_clock += delta
	var tick := bob_clock >= 0.1
	if tick:
		bob_clock = 0.0
	for i in pops.size():
		if pops[i] > 0.0:
			pops[i] = maxf(0.0, pops[i] - delta * 2.6)
			tick = true
		if not tick:
			continue
		var lift := 0.0 if still else sin(breathe * 1.6 + float(i) * 0.7) * 0.06
		var spot: Vector3 = ember_at[i] + Vector3.UP * lift
		ember_multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * (1.0 + pops[i] * 0.9)), spot))


func _light_disc(i: int) -> void:
	lit[i] = true
	lit_count += 1
	pops[i] = 0.0 if (is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.get("reduced_motion") == true) else 1.0
	discs[i].material_override = worn_lit
	ember_multi.set_instance_color(i, EMBER_LIT)
	if is_instance_valid(game) and is_instance_valid(game.sound):
		game.sound.effect("route-note-%d" % (lit_count % 3 + 1))
	# The arch's standing stones have bodies a child walks between, so the run
	# ends where the stones begin; the last two discs at the gate wake with the
	# beacon, and the drawn line still reaches the arch.
	if lit_count >= lit.size() - 2:
		_complete_run()


func _complete_run() -> void:
	for i in lit.size():
		if lit[i]:
			continue
		lit[i] = true
		lit_count += 1
		pops[i] = 0.0
		discs[i].material_override = worn_lit
		ember_multi.set_instance_color(i, EMBER_LIT)
	runs_done += 1
	beat_hold = BEAT_HOLD
	flare = 1.0
	if is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.get("reduced_motion") == true:
		wake_t = -1.0
	else:
		wake_t = 0.0
	wake_from = Vector3(arch.x, _ground(arch.x, arch.z), arch.z)
	wake_ring.position = wake_from
	if is_instance_valid(game) and is_instance_valid(game.sound):
		game.sound.effect("route-wake")
	# The beacon is not the end of the line; it is the hand-off. The light it
	# throws lands through the gate, on the island the child is already walking to.
	_wake_want()
	print("ROUTE_RUN complete runs=%d at=%s" % [runs_done, str(game.explorer.global_position.round())])


## A light that leaves the beacon and settles past the gate. It is the only new
## thing at the arch, and it is a real place in the world: the child can walk
## through and be where it landed. No prompt, no menu, no cut.
func _build_want() -> void:
	# Through the gate's own opening, not along the spawn line: the light has to sit
	# where the child would step out, which is what makes it a place and not a star.
	var dir := Vector3(-sin(gate_yaw), 0.0, -cos(gate_yaw)).normalized()
	want_to = arch + dir * WANT_BEYOND
	want_to.y = _ground(want_to.x, want_to.z) + WANT_RISE
	want_from = _beacon_base() + Vector3.UP * BEACON_HEIGHT
	want_mote = Scenery.orb(self, 0.55, want_to, Scenery.material(Color("#ffd27a"), 1.0))
	want_mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The ring stands upright and faces the gate: a hoop of gold light on the far
	# side, the shape of a door, not a dot over the grass.
	want_halo = Scenery.ring(self, 1.60, 0.11, want_to, Scenery.material(Color("#ffce7e"), 0.9))
	want_halo.rotation = Vector3(PI * 0.5, gate_yaw, 0.0)
	want_halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	want_light = OmniLight3D.new()
	want_light.light_color = Color("#ffd489")
	want_light.light_energy = 2.2
	want_light.omni_range = 10.0
	want_light.shadow_enabled = false
	want_light.position = want_to
	add_child(want_light)
	# A thin pillar under the mote: at thirteen metres a dot alone is a star; the
	# pillar makes the light a place on the ground the child can walk to.
	want_beam = Scenery.column(self, 0.26, 3.2, want_to - Vector3.UP * 1.5, Scenery.material(Color("#ffd98b"), 0.8), 7)
	want_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	want_mote.visible = false
	want_halo.visible = false
	want_beam.visible = false
	want_light.visible = false


func _wake_want() -> void:
	if want_on:
		return
	want_on = true
	want_mote.visible = true
	want_halo.visible = true
	want_beam.visible = true
	want_light.visible = true
	_place_want(want_from)
	want_t = 0.0
	print("ROUTE_WANT awake from=%s to=%s" % [str(want_from.round()), str(want_to.round())])
	if is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.get("reduced_motion") == true:
		_land_want()


func _place_want(at: Vector3) -> void:
	want_mote.global_position = at
	want_halo.global_position = at
	want_light.global_position = at
	want_beam.global_position = at - Vector3.UP * 1.5


func _land_want() -> void:
	want_t = WANT_FLY
	_place_want(want_to)
	if want_told:
		return
	want_told = true
	if is_instance_valid(game) and is_instance_valid(game.sound):
		game.sound.effect("route-inside")
	print("ROUTE_WANT landed at=%s" % str(want_to.round()))


func _mind_the_want(delta: float) -> void:
	if not want_on:
		return
	if want_t < WANT_FLY:
		want_t += delta
		var t := clampf(want_t / WANT_FLY, 0.0, 1.0)
		_place_want(want_from.lerp(want_to, t) + Vector3.UP * sin(t * PI) * 2.4)
		if t >= 1.0:
			_land_want()
		return
	want_clock += delta
	if is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.get("reduced_motion") == true:
		return
	_place_want(want_to + Vector3.UP * sin(want_clock * 1.7) * 0.12)
	var warm := want_mote.material_override as StandardMaterial3D
	if warm != null:
		warm.emission_energy_multiplier = 2.0 + sin(want_clock * 2.3) * 0.6


func _reset_run() -> void:
	lit_count = 0
	beat_idle = 0.0
	beat_hold = 0.0
	for i in lit.size():
		lit[i] = false
		pops[i] = 0.0
		discs[i].material_override = worn
		ember_multi.set_instance_color(i, EMBER_DIM)
		ember_multi.set_instance_transform(i, Transform3D(Basis(), ember_at[i]))
	print("ROUTE_RUN reset")


func _mind_the_vista() -> void:
	if vista_done or not is_instance_valid(game) or not is_instance_valid(game.explorer):
		return
	if not game.explorer.active:
		return
	var gap := Vector2(game.explorer.global_position.x - crest.x, game.explorer.global_position.z - crest.z).length()
	if gap > VISTA_RADIUS:
		return
	# Chapter 1's own walk can pass near this rise. Until the Star Lantern is lit
	# the lens is left exactly as chapter 1 left it, so its stills and timings
	# stay comparable.
	if not bool(game.progress.story.get("star-lantern-lit", false)):
		return
	vista_done = true
	if game.explorer.get("reduced_motion") != true and game.explorer.has_method("open_vista"):
		game.explorer.open_vista(VISTA_FOV - 70.0, VISTA_TIME, VISTA_HOLD)


func vista_loaded() -> bool:
	return vista_done


## Public surface the probe measures; the internals stay free to change.
func path() -> Array[Vector3]:
	return path_points


func crest_point() -> Vector3:
	return crest


func beacon_energy() -> float:
	return beacon_light.light_energy if is_instance_valid(beacon_light) else 0.0


func beacon_point() -> Vector3:
	if is_instance_valid(beacon_orb):
		return beacon_orb.global_position
	return _beacon_base() + Vector3.UP * BEACON_HEIGHT


## The run's readable state: how many discs are warm, whether the last run
## reached the beacon, and whether the line is dim and ready for another one.
func lit_total() -> int:
	return lit_count


func beat_complete() -> bool:
	return lit_count > 0 and lit_count >= lit.size()


func beat_ready() -> bool:
	return lit_count == 0


func beat_runs() -> int:
	return runs_done


## How many discs the run has in total, so the probe can prove a half-walk is
## short of the whole line without hard-coding 18.
func beat_total() -> int:
	return lit.size()


## The highest the beacon light reached on the last finished run. A child sees
## the flare for a moment, so the probe has to read its peak, not a later frame.
func last_wake_energy() -> float:
	return peak_wake



## The want's public surface: awake, settled on the far side, and where it is.
func want_awake() -> bool:
	return want_on


func want_settled() -> bool:
	return want_on and want_t >= WANT_FLY


func want_point() -> Vector3:
	return want_to


func ember_point(i: int) -> Vector3:
	return ember_at[clampi(i, 0, ember_at.size() - 1)]


## The terrain height under a point, and only the terrain. A plain downward ray
## from 60 m hits whatever is highest there: a tree, the arch, or the child's own
## body at the spawn. A disc placed on that hit floats at eye height and its pale
## top fills the lower half of the first frame. Skip every non-ground collider and
## ask again, so the path always lies on the grass.
func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)
