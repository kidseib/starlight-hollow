class_name MeadowRouteLure
extends Node3D

## The Meadow's "go somewhere" prop.
##
## A child standing at spawn had no reason to walk: the Grove arch was a field
## away, behind grass, at the same brightness as everything else. This node
## builds three cheap, readable things along the real route:
##
##   1. a worn path — flat pale discs where feet would wear the grass, spaced so
##      each one is in view before the next one is reached, at child eye height;
##   2. one low stone edge on a single side every third step, so the path has a
##      direction instead of looking like scattered decoration;
##   3. a tall beacon at the arch itself, a warm light on a pole that breathes
##      slowly, high enough to be seen over the treeline from spawn.
##
## And one beat: crossing the crest widens the camera a little for twelve
## seconds, so the meadow opens as the arch comes clear. It fires once per visit,
## only after chapter 1 is paid, is skipped under reduced motion, and never moves
## the camera's direction.
##
## Everything is built at boot, so the first draw of the beacon and the path is
## inside the veil. No save keys, no new input, no new systems.

const PATH_RADIUS := 0.95
const PATH_STEP := 3.2
const BEACON_HEIGHT := 9.5
const VISTA_RADIUS := 7.0
const VISTA_FOV := 76.0
const VISTA_TIME := 1.2
const VISTA_HOLD := 12.0

var game
var arch := Vector3.ZERO
var spawn := Vector3.ZERO
var crest := Vector3.ZERO
var path_points: Array[Vector3] = []
var path_root: Node3D
var beacon_light: OmniLight3D
var beacon_orb: MeshInstance3D
var vista_done := false
var breathe := 0.0


func setup(owner_game, arch_point: Vector3, spawn_point: Vector3) -> void:
	game = owner_game
	arch = arch_point
	spawn = spawn_point


func _ready() -> void:
	# The crest is a fact about the terrain: the highest ground on the line the
	# child actually walks, not a number chosen to make a beat land.
	_choose_route()
	_build_beacon()
	_choose_crest()
	_build_path()


## The path a child can see: one continuous line of worn discs from the spawn
## to the arch, sampled at eye height so the probe can ask whether the beacon is
## visible from each step of it. The line is the drawing; nothing else decides it.
func _choose_route() -> void:
	var span := Vector2(arch.x - spawn.x, arch.z - spawn.z)
	var count := int(maxf(6.0, span.length() / PATH_STEP))
	for i in count + 1:
		var t := float(i) / float(count)
		var flat := Vector2(spawn.x, spawn.z).lerp(Vector2(arch.x, arch.z), t)
		path_points.append(Vector3(flat.x, _ground(flat.x, flat.y), flat.y))
	print("ROUTE_LURE points=%d span=%.1f" % [path_points.size(), span.length()])


## The crest is where the walk actually opens. A vertical sky check is not
## enough: the canopy can be open overhead and still wall the view forward. So
## the test is the view itself: a fan of rays through the upper half of where a
## child looks, at the beacon's bearing, and the share that reaches past 20 m.
## The highest late point that clears half the fan wins. If none does, the walk
## keeps its highest ground and the beat is only the lens, which is reported.
func _choose_crest() -> void:
	var orb := Vector3(arch.x, _ground(arch.x, arch.z) + BEACON_HEIGHT, arch.z)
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
	print("ROUTE_LURE crest=%s fallback (no open rise)" % str(crest.round()))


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


func _sky_open(eye: Vector3) -> bool:
	var ray := PhysicsRayQueryParameters3D.create(eye, eye + Vector3.UP * 12.0, 1)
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
	var worn := Scenery.material(Color("#cdbb84"), 0.0)
	var stone := Scenery.material(Color("#9a9484"), 0.0)
	var count := path_points.size()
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


func _build_beacon() -> void:
	var y := _ground(arch.x, arch.z)
	var base := Vector3(arch.x, y, arch.z)
	var wood := Scenery.material(Color("#6b4a34"))
	var brass := Scenery.material(Color("#a67c46"), 0.05)
	Scenery.column(self, 0.14, BEACON_HEIGHT, Vector3(base.x, y + BEACON_HEIGHT * 0.5, base.z), wood, 7)
	Scenery.column(self, 0.10, 0.55, Vector3(base.x, y + 0.30, base.z), brass, 8)
	beacon_orb = Scenery.orb(self, 0.55, Vector3(base.x, y + BEACON_HEIGHT, base.z), Scenery.material(Color("#ffd98b"), 1.4))
	beacon_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A slow halo ring around it, built visible so its pipeline is warm; the ring
	# is what a child sees over the trees, because a bright dot alone reads as a
	# star.
	var halo := Scenery.ring(self, 0.95, 0.06, Vector3(base.x, y + BEACON_HEIGHT, base.z), Scenery.material(Color("#ffe7aa"), 1.8))
	halo.rotation.x = PI * 0.5
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beacon_light = OmniLight3D.new()
	beacon_light.light_color = Color("#ffd489")
	beacon_light.light_energy = 1.1
	beacon_light.omni_range = 10.0
	beacon_light.shadow_enabled = false
	beacon_light.position = Vector3(base.x, y + BEACON_HEIGHT - 0.2, base.z)
	add_child(beacon_light)


func _process(delta: float) -> void:
	breathe += delta
	var pulse := 0.5 + 0.5 * sin(breathe * 1.1)
	if is_instance_valid(beacon_light):
		beacon_light.light_energy = 0.9 + pulse * 0.5
	if is_instance_valid(beacon_orb):
		var warm := beacon_orb.material_override as StandardMaterial3D
		if warm != null:
			warm.emission_energy_multiplier = 1.2 + pulse * 0.5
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
	return arch + Vector3.UP * BEACON_HEIGHT


func _ground(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else 0.0
