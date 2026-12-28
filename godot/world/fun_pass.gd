class_name FunPass
extends Node3D

## The 11.18 fun layer. It is deliberately not another lesson: every prop is
## something a child can run into, jump on, zap or knock over on the way to the
## next authored beat. The route samples the same world-space anchors the story
## already uses, so density follows the walk instead of clustering at stations.

signal narrated(line: Array)
signal prize_taken(at: Vector3, big: bool, streak: int, total: int)
## 634: every MILESTONE_EVERY-th pickup of a visit. One soft HUD pulse, one
## low two-note answer. No reward changes, no save change.
signal milestone(count: int)

const StaticBatch = preload("res://world/static_geometry_batch.gd")
const PICKUP_GAP := 12.0
const MAX_INTERACTIONS_PER_ZONE := 40
const MAX_PICKUPS_PER_ZONE := 40
## 441: the Meadow pickup cut (40 -> 24) was tried and reverted. The existing
## tests/first_sixty_smoke.gd rule "No interaction gap exceeds five seconds"
## failed at 24 (7.2 s), 28 (5.5 s), 30 (7.1 s), 32 (6.6 s) and 34 (stuck) pickups,
## so the Meadow keeps all 40 route pickups (same count and order as before 441).
const MEADOW_PICKUPS := MAX_PICKUPS_PER_ZONE
## 623d: pickup index -> metres along the route (+ toward the next route point).
const ROUTE_NUDGE := {28: 2.0}
const BASE_RATE := 22050
## 323: the highest base a pickup can have above its own ground and still be
## hand-reachable for the walk-in pickup. The 32 standing/lowered pickups sit
## at 0.88 m and 0.43 m; the 8 elevated pickups sit at 1.60 m (1.49–1.71 m with
## the bob), above a child's head, so those stay on the aimed zap only.
const WALK_IN_MAX_BASE_HEIGHT := 1.10
## 340: one pickup per opening zone is taken only while crouched. It stays a
## walk-in pickup (same 126 total, same 24 elevated and 96 walk-in), lowered
## 0.45 m under a low wooden cover so the reason to duck is visible.
const CROUCH_PICKUP_INDEX := 39
const CROUCH_PROMPT := "Shift  Duck under"
const CROUCH_PROMPT_RADIUS := 3.2
## 331: a rise of sparkle feedback for a child who takes orbs quickly. The window
## is generous enough for a walk between route pickups; the pitch, burst and
## camera kick grow with the streak and cap at five. Every third take adds the
## high flourish notes and the HUD "N in a row!" line.
const STREAK_WINDOW := 2.5
const STREAK_FLOURISH_EVERY := 3
const STREAK_CAP := 5
## 331: a quiet diegetic wisp of sparkles points toward the next orb, portal or
## dark lantern only after the child has stood still for a few seconds.
const GUIDE_IDLE := 3.8
const GUIDE_COOLDOWN := 4.5
const GUIDE_RANGE := 30.0
const FLASH_POOL := 4
## 331: short rising chimes, synthesised once at boot. Normal, big and streak.
const CHIME_NOTES := [880.0, 1174.66, 1567.98]
const CHIME_BIG_NOTES := [987.77, 1318.51, 1975.53]
const CHIME_STREAK_NOTES := [880.0, 1174.66, 1567.98, 2093.0, 2637.0]
const GUIDE_NOTES := [1046.5, 1318.51]
const MILESTONE_EVERY := 5
const MILESTONE_NOTES := [261.63, 392.0]

var zone_id := ""
var definition: Dictionary
var save: AdventureSave
var player: Explorer
var ground: Callable
var route_points: Array[Vector3] = []
var pickups: Array[Dictionary] = []
var covers: Array[Node3D] = []
var pads: Array[Dictionary] = []
var pots: Array[Dictionary] = []
var puffs: Array[Dictionary] = []
var interactions := 0
var pickup_count := 0
var pad_count := 0
var pot_count := 0
var puff_count := 0
var clatter_count := 0
var bonk_count := 0
var interaction_times: Array[float] = []
var feedback_count := 0
## 331: reward-beat state. All counters are read by the focused probe; none of
## them changes what an orb pays or what is saved.
var taken_count := 0
var streak := 0
var last_streak := 0
var sound_plays := 0
var last_sound := ""
var sound_log: Array[String] = []
var guide_pulses := 0
var _still_time := 0.0
var _guide_cooldown := 0.0
var _last_take_time := -100.0
var _flash_slots: Array[MeshInstance3D] = []
var _flash_next := 0

var burst: CPUParticles3D
var guide_particles: CPUParticles3D
var audio: AudioStreamPlayer3D
var _tones := {}
var _rng := RandomNumberGenerator.new()
var _time := 0.0
var _clatter: Node3D
var _clatter_done := false
var _bonk: StorybookCreature
var _bonk_target: ZapTarget
var _landing_cooldown := 0.0
var _route_driven := false


func setup(id: String, data: Dictionary, checkpoint: AdventureSave, explorer: Explorer, ground_fn: Callable) -> void:
	zone_id = id
	definition = data
	save = checkpoint
	player = explorer
	ground = ground_fn


func _ready() -> void:
	# 287: the zone's loose props answer a wind puff. One entry in the group,
	# not forty: this node moves its own children and returns the count.
	add_to_group("wind_props")
	if player == null:
		player = get_tree().get_first_node_in_group("explorer") as Explorer
	_rng.seed = hash(zone_id) ^ 0x11_18
	_build_audio()
	_build_burst()
	_build_feel()
	_build_route()
	_build_pickups()
	_build_pads()
	_build_pots()
	_build_puffs()
	_build_clatter()
	_build_bonk_buddy()
	# 265: a pad, a pot and a puff each move as one node, and their pieces never
	# move relative to it, so each one batches inside itself. Same art, fewer
	# objects for the reveal frame to prepare, and the first-draw cost on this
	# renderer is paid per object.
	if OS.get_environment("STARLIGHT_QA_NO_PREMERGE") != "1":
		for item in pads:
			StaticBatch.merge_group(item.node)
		for item in pots:
			StaticBatch.merge_group(item.node)
		for item in puffs:
			StaticBatch.merge_group(item.node)
		for cover in covers:
			StaticBatch.merge_group(cover)


## Piece 234: a zone that is cached is out of the tree, and this layer goes quiet
## with it. 233 found the explorer's landing still reaching the fun layer of the
## zone the child had left: `_burst` read the global transform of nodes that were
## no longer in the world, and `_play` asked for audio on them, so a landing in the
## Falls spoke — and errored — for the Meadow. The connections follow the node in
## and out of the tree instead of being made once in `_ready`.
func _enter_tree() -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("explorer") as Explorer
	if not is_instance_valid(player):
		return
	if not player.landed.is_connected(_on_landed):
		player.landed.connect(_on_landed)
	if not player.wall_touched.is_connected(_on_wall):
		player.wall_touched.connect(_on_wall)
	if not player.zap_fired.is_connected(_on_zap):
		player.zap_fired.connect(_on_zap)


func _exit_tree() -> void:
	if not is_instance_valid(player):
		return
	if player.landed.is_connected(_on_landed):
		player.landed.disconnect(_on_landed)
	if player.wall_touched.is_connected(_on_wall):
		player.wall_touched.disconnect(_on_wall)
	if player.zap_fired.is_connected(_on_zap):
		player.zap_fired.disconnect(_on_zap)


func _process(delta: float) -> void:
	_time += delta
	_landing_cooldown = maxf(0.0, _landing_cooldown - delta)
	_mind_guide(delta)
	for i in pickups.size():
		var item: Dictionary = pickups[i]
		var node: Node3D = item.node
		if item.taken or not is_instance_valid(node):
			continue
		var base: Vector3 = item.base
		node.position.y = base.y + sin(_time * 2.7 + i * 1.13) * 0.11
		node.rotation.y += delta * (1.2 if i % 3 == 0 else 0.75)
		# 321: the walk-in pickup was a 3D distance to the orb, so the child's
		# height changed it: the one pickup that crouches 0.45 m had a 1.385 m
		# horizontal circle for a standing child and 1.153 m for a child held
		# 0.45 m lower, and a standing pickup only 1.153 m / 0.575 m. The gap
		# is now on the ground plane, as the find's own reach is, so a crouched
		# child picks up exactly what a standing child picks up and the lowered
		# pickup gives what any other pickup gives.
		# 323: only the hand-reachable pickups take the flat walk-in; the 8
		# elevated pickups (base 1.60 m, above a child's head) stay on the aimed
		# zap, so walking under a bobbing orb does not pull it into the hand.
		if bool(item.walk_in) and is_instance_valid(player):
			var flat_gap := Vector2(player.global_position.x - node.global_position.x,
				player.global_position.z - node.global_position.z).length()
			if flat_gap < 1.45:
				_take_pickup(i)
	for i in pads.size():
		var pad: Dictionary = pads[i]
		var node: Node3D = pad.node
		if not pad.used and is_instance_valid(node) and is_instance_valid(player):
			if player.global_position.distance_to(node.global_position) < 1.15 and player.is_on_floor():
				_pop_pad(i)
	if not _clatter_done and is_instance_valid(_clatter) and is_instance_valid(player):
		if player.global_position.distance_to(_clatter.global_position) < 1.7:
			_topple_clatter()
	if is_instance_valid(_bonk) and is_instance_valid(player):
		_bonk.look_at_node(player)
		if _bonk_target != null and _bonk_target.collision_layer == 0 and _bonk_target.get_meta("cool", 0.0) <= 0.0:
			_bonk_target.set_deferred("collision_layer", 2)


func _build_audio() -> void:
	audio = AudioStreamPlayer3D.new()
	audio.name = "FunAudio"
	audio.unit_size = 9.0
	audio.max_distance = 34.0
	audio.max_polyphony = 3
	add_child(audio)
	# 331: synthesise the short rising chimes once, at boot, so a take never
	# pays waveform generation on its own frame.
	for notes: Array in [CHIME_NOTES, CHIME_BIG_NOTES, CHIME_STREAK_NOTES, GUIDE_NOTES, MILESTONE_NOTES]:
		_chime_stream(notes)
	_zap_tick_stream()


func _build_burst() -> void:
	burst = CPUParticles3D.new()
	burst.name = "FunBurst"
	burst.amount = 24
	burst.lifetime = 0.72
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 76.0
	burst.initial_velocity_min = 1.0
	burst.initial_velocity_max = 2.8
	burst.gravity = Vector3(0, -4.6, 0)
	burst.scale_amount_min = 0.32
	burst.scale_amount_max = 0.95
	var spark := SphereMesh.new()
	spark.radius = 0.045
	spark.height = 0.09
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff1ad"), 1.5)
	burst.mesh = spark
	add_child(burst)
	burst.emitting = false


## 331: the take's flash and the idle guide, both built once and pooled. The
## flash is one bright additive sphere that swells and fades over 0.2 s; four
## slots cover overlapping takes without an allocation. The guide is a single
## one-shot emitter of ten soft motes that drifts low toward the next place.
func _build_feel() -> void:
	var flash_mat := StandardMaterial3D.new()
	flash_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	flash_mat.albedo_color = Color("#fff0b0")
	flash_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.30
	flash_mesh.height = 0.60
	flash_mesh.radial_segments = 8
	flash_mesh.rings = 5
	flash_mesh.material = flash_mat
	for i in FLASH_POOL:
		var slot := MeshInstance3D.new()
		slot.name = "TakeFlash%d" % i
		slot.mesh = flash_mesh
		slot.material_override = flash_mat
		slot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slot.visible = false
		add_child(slot)
		_flash_slots.append(slot)
	guide_particles = CPUParticles3D.new()
	guide_particles.name = "GuideSparkles"
	guide_particles.amount = 10
	guide_particles.lifetime = 0.85
	guide_particles.one_shot = true
	guide_particles.explosiveness = 0.25
	guide_particles.local_coords = false
	guide_particles.spread = 6.0
	guide_particles.initial_velocity_min = 2.0
	guide_particles.initial_velocity_max = 2.8
	guide_particles.gravity = Vector3(0, 0.35, 0)
	guide_particles.scale_amount_min = 0.35
	guide_particles.scale_amount_max = 0.80
	guide_particles.color = Color("#fff2c4")
	var mote := SphereMesh.new()
	mote.radius = 0.045
	mote.height = 0.09
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#ffe9a8"), 1.7)
	guide_particles.mesh = mote
	add_child(guide_particles)
	guide_particles.visible = false
	guide_particles.emitting = false
	guide_particles.finished.connect(func() -> void:
		if is_instance_valid(guide_particles):
			guide_particles.emitting = false
			guide_particles.visible = false
	)


func _build_route() -> void:
	var anchors: Array[Vector3] = []
	_add_anchor(anchors, AdventureContent.vec(definition.get("spawn", [0, 0, 0])))
	var opening: Dictionary = definition.get("opening", {})
	for beam: Dictionary in opening.get("sunbeams", []):
		_add_anchor(anchors, AdventureContent.vec(beam.get("at", [0, 0, 0])))
	if not opening.get("spark", {}).is_empty():
		_add_anchor(anchors, AdventureContent.vec(opening.spark.at))
	if not opening.get("starling", {}).is_empty():
		_add_anchor(anchors, AdventureContent.vec(opening.starling.at))
	for station: Dictionary in definition.get("stations", []):
		_add_anchor(anchors, AdventureContent.vec(station.get("at", [0, 0, 0])))
	for portal: Dictionary in definition.get("portals", []):
		_add_anchor(anchors, AdventureContent.vec(portal.get("at", [0, 0, 0])))
	# The zone's authored sparkle field is already placed on traversable ground;
	# append it last so its points never pull the route through a wall.
	for point: Array in definition.get("sparkles", []):
		_add_anchor(anchors, AdventureContent.vec(point))
	if anchors.size() < 2:
		return
	# Walk the authored anchors as one continuous path and place a pickup every
	# PICKUP_GAP metres. Per-segment placement used to put a sparkle in every
	# short anchor segment, which made the trail dense at corners and sparse on
	# the long walk; the measured route runs at 31 interactions/minute with a
	# 4.6 s slowest gap (deliberately denser than the 3–5 s brief; see QA doc).
	var travelled := 0.0
	var next_at := PICKUP_GAP
	for i in range(1, anchors.size()):
		var from := anchors[i - 1]
		var to := anchors[i]
		var distance := Vector2(to.x - from.x, to.z - from.z).length()
		if distance < 0.4:
			continue
		while travelled + distance >= next_at:
			var t := (next_at - travelled) / distance
			var point := from.lerp(to, t)
			# Make the chain breathe: alternating shoulders keep pickups off the
			# exact centre line while staying inside one body-width of the path.
			var side := 1.0 if route_points.size() % 2 == 0 else -1.0
			point.x += sin(route_points.size() * 1.7) * 0.28
			point.z += side * 0.16
			point.y = _ground_at(point.x, point.z)
			if point.distance_to(Vector3.ZERO) >= 0.2:
				route_points.append(point)
			if route_points.size() >= MAX_INTERACTIONS_PER_ZONE:
				break
			next_at += PICKUP_GAP
		if route_points.size() >= MAX_INTERACTIONS_PER_ZONE:
			break
		travelled += distance
	if route_points.is_empty() and not anchors.is_empty():
		route_points.append(anchors[0])


func _add_anchor(anchors: Array[Vector3], point: Vector3) -> void:
	if point.distance_to(Vector3.ZERO) < 0.1:
		return
	for existing in anchors:
		if existing.distance_to(point) < 2.5:
			return
	point.y = _ground_at(point.x, point.z)
	anchors.append(point)


func _build_pickups() -> void:
	# Route points are already arc-spaced, so take every one. A coarser stride
	# left visible 6-8 second walking holes on the long Meadow legs.
	# 441: the Meadow keeps all 40 route points (the 24-pickup cut broke the
	# first_sixty 5 s interaction-gap rule; see MEADOW_PICKUPS).
	var target := _target_pickups()
	var total := route_points.size()
	if total == 0:
		return
	for k in mini(target, total):
		if pickups.size() >= target:
			break
		var i := 0 if target <= 1 else mini(int(round(float(k) * float(total - 1) / float(target - 1))), total - 1)
		# Keep the authored station footprint readable; a pickup should reward
		# motion, not hide behind the sign a child is already looking at. Nudge it
		# to the shoulder instead of deleting that link in the chain, or two
		# skipped points become one six-second hole in the opening walk.
		var point := route_points[i]
		# 623d: measured nudge along the route (metres, + = toward route_points[i + 1])
		# for a pickup the clear-of-props slide took off its route. Only pickup 28
		# of the meadow: its route point sits on the pond edge, the slide pushed it
		# 1.66 m south into a birch crown (hidden from the route at 1.5 m and 3 m),
		# and at +2.0 m along its own route it stands on open ground, clear of
		# colliders and visible from the route. See docs/qa/623d-pickup-check.md.
		if zone_id == "meadow" and ROUTE_NUDGE.has(i):
			point = _along_route(i, float(ROUTE_NUDGE[i]))
		if _near_station(route_points[i], 2.6):
			for station: Dictionary in definition.get("stations", []):
				var at := AdventureContent.vec(station.get("at", [0, 0, 0]))
				var away := point - at
				away.y = 0.0
				if away.length() < 0.1:
					away = Vector3.RIGHT
				if Vector2(point.x - at.x, point.z - at.z).length() < 2.6:
					point += away.normalized() * (3.4 if zone_id == "meadow" else 5.0)
					break
		# The pond bridge sits on this leg of path 4. One pickup sat at eye
		# height in front of the deck and hid it, so that one crouches: same
		# place on the route, same count, out of the sight line.
		var along := PondBridgeFrame.along_of(point)
		var across := PondBridgeFrame.across_of(point)
		var crouches := along > 7.0 and along < 9.6 and absf(across) < 1.0
		var elevated := pickups.size() % 5 == 2
		var crouch_only := pickups.size() == _crouch_index()
		point.y += 0.18 if elevated else 0.0
		point.x += 0.35 if pickups.size() % 2 == 0 else -0.35
		point = _clear_of_props(point, i)
		point = _clear_of_portals(point, elevated, i)
		point = _clear_of_pickups(point, i, elevated)
		point.y = _ground_at(point.x, point.z) + (0.72 if elevated else 0.0)
		if crouches or crouch_only:
			point.y -= 0.45
		_create_pickup(point, pickups.size() % 6 == 0, crouch_only)
	pickup_count = pickups.size()


## A route point can land on a prop collider (the Grove-portal leg did), and
## `_ground_at` then reports the prop top as ground, floating the pickup above
## walkable ground on top of the prop. Slide it the shortest way to a walkable
## spot whose raycast ground agrees with the terrain probe, clear of portals.
func _clear_of_props(point: Vector3, index: int) -> Vector3:
	var island := get_parent() as Node3D
	if island == null or not island.is_inside_tree():
		return point
	var raw := _ground_at(point.x, point.z)
	var terrain := float(GroundProbe.height(island, point.x, point.z, raw))
	if absf(raw - terrain) <= 0.25:
		return point
	var before: Vector3 = route_points[maxi(index - 1, 0)]
	var after: Vector3 = route_points[mini(index + 1, route_points.size() - 1)]
	var tangent := Vector3(after.x - before.x, 0.0, after.z - before.z)
	if tangent.length() > 0.1:
		tangent = tangent.normalized()
	else:
		tangent = Vector3(1.0, 0.0, 0.0)
	var dirs: Array = [tangent, -tangent,
		Vector3(-tangent.z, 0.0, tangent.x), Vector3(tangent.z, 0.0, -tangent.x)]
	var portals: Array = definition.get("portals", [])
	# 624b: first take the nearest walkable spot the child can reach from the
	# route point before this one without meeting a solid (see _approach_clear).
	# The route point at (10.67, 8.18) lands on the market pavilion counter; the
	# plain nearest-spot slide pushed pickup 6 through the pavilion to its far
	# side (12.66, 6.42), so the trail from pickup 5 crossed the stall and
	# first_sixty fell from 31 to 6.0 touches a minute. The same candidate
	# search without that test is the fallback, unchanged.
	for need_approach: bool in [true, false]:
		for radius: float in [1.6, 2.4, 3.2, 4.0, 4.8]:
			for dir: Vector3 in dirs:
				var cx := point.x + dir.x * radius
				var cz := point.z + dir.z * radius
				var clear_of_portal := true
				for spec: Dictionary in portals:
					var at := AdventureContent.vec(spec.at)
					if Vector2(cx - at.x, cz - at.z).length() < 4.0:
						clear_of_portal = false
						break
				if not clear_of_portal:
					continue
				if not _open_ground(island, cx, cz):
					continue
				if need_approach and not _approach_clear(island, cx, cz, index):
					continue
				if _portal_safe_at(island, cx, cz, _is_elevated_index(index)):
					return Vector3(cx, _ground_at(cx, cz), cz)
	return point


## 624b: true when a child can walk from the route point before `index` to
## (cx, cz) without meeting a solid body at ankle, waist or eye height. Terrain
## hits are ignored: the ground is the walk itself.
func _approach_clear(island: Node3D, cx: float, cz: float, index: int) -> bool:
	var from: Vector3 = route_points[maxi(index - 1, 0)]
	var a := Vector3(from.x, _ground_at(from.x, from.z), from.z)
	var b := Vector3(cx, _ground_at(cx, cz), cz)
	var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
	if flat.length() < 0.6:
		return true
	var dir := flat.normalized()
	var base_y := maxf(a.y, b.y)
	var space := island.get_world_3d().direct_space_state
	for lift: float in [0.35, 1.0, 1.55]:
		var p := Vector3(a.x, base_y + lift, a.z) + dir * 0.45
		var q := Vector3(b.x, base_y + lift, b.z) - dir * 0.45
		if p.distance_to(q) < 0.05:
			continue
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(p, q, 1))
		if hit.is_empty():
			continue
		var body := hit.get("collider") as Node
		if body == null or String(body.name) != "GroundCollision":
			return false
	return true


## 623d: a route point moved `metres` along the route's own polyline (+ toward
## route_points[i + 1], - toward route_points[i - 1]), on terrain height.
func _along_route(i: int, metres: float) -> Vector3:
	var cur: Vector3 = route_points[i]
	var left := absf(metres)
	var step := 1 if metres >= 0.0 else -1
	var k := i
	while left > 0.0001:
		var j := k + step
		if j < 0 or j >= route_points.size():
			break
		var nxt: Vector3 = route_points[j]
		var seg := Vector2(nxt.x - cur.x, nxt.z - cur.z).length()
		if seg <= 0.0001:
			k = j
			continue
		if seg >= left:
			var p: Vector3 = cur.lerp(nxt, left / seg)
			p.y = _ground_at(p.x, p.z)
			return p
		left -= seg
		cur = nxt
		k = j
	cur.y = _ground_at(cur.x, cur.z)
	return cur


func _target_pickups() -> int:
	return MEADOW_PICKUPS if zone_id == "meadow" else MAX_PICKUPS_PER_ZONE


## 441: the crouch-only pickup is the last route pickup (index 39).
func _crouch_index() -> int:
	return _target_pickups() - 1


func _is_elevated_index(index: int) -> bool:
	return index % 5 == 2


## True when the centre and a 1 m ring around it are on open terrain: no
## rock, tree or prop collider rises through the pickup's standing space.
func _open_ground(island: Node3D, cx: float, cz: float) -> bool:
	for radius: float in [0.0, 1.0]:
		for a in (1 if radius == 0.0 else 8):
			var ang := 0.0 if radius == 0.0 else TAU * float(a) / 8.0
			var px := cx + cos(ang) * radius
			var pz := cz + sin(ang) * radius
			var raw := _ground_at(px, pz)
			var terrain := float(GroundProbe.height(island, px, pz, raw))
			if absf(raw - terrain) > 0.25:
				return false
	return true


## A pickup placed inside a portal's reach is taken and then the arch fires
## before the pop can finish. Slide it away from the nearest portal until the
## whole pickup reach is outside the 2.35 m trigger sphere.
## 641: the Star Tree's move to (-8, -5) brought two route legs within a metre
## of each other south-east of the trunk, and two pickups landed 1.06 m apart
## (#4 and #16). A child took the later one on the earlier leg, and the later
## leg then had an empty stretch (first_sixty gap 6.9 s against the 5.0 s
## bar). A walk-in pickup is taken anywhere inside a 1.45 m circle, so two
## pickups closer than twice that are one pickup to the child. Every pickup
## now keeps 3.0 m from all pickups placed before it; when its own route spot
## is too close it steps along its route (either direction, smallest step
## first) to the first open, portal-safe spot that keeps that distance. Same
## count, same order, same route line.
const PICKUP_SEPARATION := 3.0
const PICKUP_SEPARATION_STEP := 0.5
const PICKUP_SEPARATION_MAX := 8.0


func _clear_of_pickups(point: Vector3, index: int, elevated: bool) -> Vector3:
	if pickups.is_empty() or _pickup_gap(point) >= PICKUP_SEPARATION:
		return point
	var island := get_parent() as Node3D
	if island == null or not island.is_inside_tree():
		return point
	var jitter := 0.35 if pickups.size() % 2 == 0 else -0.35
	var steps := int(round(PICKUP_SEPARATION_MAX / PICKUP_SEPARATION_STEP))
	for step in range(1, steps + 1):
		for sign: float in [1.0, -1.0]:
			var cand := _along_route(index, float(step) * PICKUP_SEPARATION_STEP * sign)
			cand.x += jitter
			cand = _clear_of_props(cand, index)
			cand = _clear_of_portals(cand, elevated, index)
			if _pickup_gap(cand) < PICKUP_SEPARATION:
				continue
			if not _open_ground(island, cand.x, cand.z):
				continue
			if not _portal_safe_at(island, cand.x, cand.z, elevated):
				continue
			return Vector3(cand.x, _ground_at(cand.x, cand.z), cand.z)
	return point


func _pickup_gap(point: Vector3) -> float:
	var best := 1.0e9
	for item: Dictionary in pickups:
		var base: Vector3 = item.base
		best = minf(best, Vector2(point.x - base.x, point.z - base.z).length())
	return best


func _clear_of_portals(point: Vector3, elevated: bool, index: int) -> Vector3:
	var island := get_parent() as Node3D
	if island == null or not island.is_inside_tree():
		return point
	if _portal_safe_at(island, point.x, point.z, elevated):
		return point
	var portals: Array = definition.get("portals", [])
	var nearest := Vector3.ZERO
	var nearest_d := 1.0e9
	for spec: Dictionary in portals:
		var at := AdventureContent.vec(spec.at)
		var d := Vector2(point.x - at.x, point.z - at.z).length()
		if d < nearest_d:
			nearest_d = d
			nearest = at
	var away := Vector2(point.x - nearest.x, point.z - nearest.z)
	if away.length() < 0.01:
		away = Vector2(1.0, 0.0)
	away = away.normalized()
	# Prefer sliding along the route's own leg so the pickup stays on the path
	# the child walks; 329 measured the radial slide changing the opening route.
	var dirs: Array = []
	for neighbor in [mini(index + 1, route_points.size() - 1), maxi(index - 1, 0)]:
		if neighbor == index:
			continue
		var nb: Vector3 = route_points[neighbor]
		var along := Vector2(nb.x - point.x, nb.z - point.z)
		if along.length() > 0.2:
			along = along.normalized()
			if not dirs.has(along):
				dirs.append(along)
	dirs.append_array([away, away.rotated(PI * 0.25), away.rotated(-PI * 0.25),
		away.rotated(PI * 0.5), away.rotated(-PI * 0.5)])
	for step in range(1, 15):
		var radius := 0.25 * float(step)
		for dir: Vector2 in dirs:
			var cx := point.x + dir.x * radius
			var cz := point.z + dir.y * radius
			var raw := _ground_at(cx, cz)
			var terrain := float(GroundProbe.height(island, cx, cz, raw))
			if absf(raw - terrain) > 0.25:
				continue
			if not _open_ground(island, cx, cz):
				continue
			if _portal_safe_at(island, cx, cz, elevated):
				return Vector3(cx, raw, cz)
	return point


## True when every point the child can stand on to take this pickup is outside
## the portal's 2.35 m trigger sphere (island_runtime.gd) with 0.10 m to spare
## for the sampled circle. A walk-in pickup is taken anywhere inside a 1.45 m
## horizontal circle around its centre; an elevated pickup is aimed, so the
## child can stand under it. Test the whole circle at the child's feet against
## the portal's 3D position, including its height offset. 329: the old check
## tested one point on the far side of the pickup, so pickups still sat inside
## the trigger and lost their pop.
func _portal_safe_at(island: Node3D, cx: float, cz: float, elevated: bool) -> bool:
	# 2.35 m trigger in island_runtime.gd plus 0.10 m of clearance.
	const CLEAR := 2.45
	var reach := 0.0 if elevated else 1.45
	for spec: Dictionary in definition.get("portals", []):
		var p := AdventureContent.vec(spec.at)
		var dx := cx - p.x
		var dz := cz - p.z
		var d := Vector2(dx, dz).length()
		if d >= CLEAR + reach:
			continue
		if d < 0.01:
			return false
		var away := Vector2(dx, dz) / d
		var points := 1 if elevated else 13
		for i in points:
			var pt := Vector2(cx, cz)
			if i > 0:
				pt += away.rotated(TAU * float(i - 1) / 12.0) * reach
			var gy := float(GroundProbe.height(island, pt.x, pt.y, _ground_at(pt.x, pt.y)))
			if Vector3(pt.x, gy, pt.y).distance_to(p) < CLEAR:
				return false
	return true


func _create_pickup(at: Vector3, big: bool, crouch_only := false) -> void:
	var key := "%s:%d" % [zone_id, pickups.size()]
	var saved_taken := save != null and save.orbs.has(key)
	var node := Node3D.new()
	node.name = "FunPickup%d" % pickups.size()
	add_child(node)
	node.position = at + Vector3.UP * 0.88
	# 323: how high this pickup's base sits above its own ground decides
	# whether walking into it can take it: 0.88 m standing, 0.43 m lowered,
	# 1.60 m elevated. The constant is 1.10 m, between those heights.
	var base_above_ground := node.position.y - _ground_at(at.x, at.z)
	var walk_in := base_above_ground <= WALK_IN_MAX_BASE_HEIGHT
	var gold := Color("#ffe58c") if not big else Color("#ffc857")
	# 265: the stretch is in the mesh, not on the node, so the orb and its ring can
	# be batched into one object. One pickup was two meshes for the reveal frame to
	# prepare, and there are up to forty pickups along a route.
	Scenery.orb_y(node, 0.34 if big else 0.20, 1.35, Vector3.ZERO, Scenery.material(gold, 1.05))
	var ring := Scenery.ring(node, 0.44 if big else 0.28, 0.027, Vector3.ZERO, Scenery.material(Color("#fff4c2"), 0.9))
	ring.rotation.x = PI * 0.5
	var target := ZapTarget.new(Vector3(1.25, 1.25, 1.25) if big else Vector3(1.0, 1.0, 1.0))
	node.add_child(target)
	target.set_meta("whisk", true)  # 534: a Leafwhisk click collects a pickup too.
	target.zapped.connect(_take_pickup.bind(pickups.size()))
	if OS.get_environment("STARLIGHT_QA_NO_PREMERGE") != "1":
		StaticBatch.merge_group(node)
	pickups.append({"node": node, "base": node.position, "taken": saved_taken, "big": big, "target": target, "walk_in": walk_in, "crouch_only": crouch_only, "key": key})
	if crouch_only:
		_build_crouch_cover(at)
	if saved_taken:
		# 508: taken on an earlier visit. No orb and no target, and it counts in
		# this visit's tally so the HUD number always matches the save file.
		node.visible = false
		target.collision_layer = 0
		taken_count += 1


## 340: a low four-post wooden ledge over the crouch pickup. It is visual only
## (no collider), so it adds no movement physics and cannot change reach or the
## aim ray. Its roof underside is 0.88 m above the ground, under a standing
## child's head and above the bobbing orb.
func _build_crouch_cover(at: Vector3) -> void:
	var cover := Node3D.new()
	cover.name = "CrouchCover%d" % covers.size()
	add_child(cover)
	cover.position = Vector3(at.x, _ground_at(at.x, at.z), at.z)
	var wood := Scenery.material(Color("#b98a5e"))
	for sx in [-0.82, 0.82]:
		for sz in [-0.56, 0.56]:
			Scenery.box(cover, Vector3(0.14, 0.88, 0.14), Vector3(sx, 0.44, sz), wood)
	Scenery.box(cover, Vector3(1.90, 0.14, 1.40), Vector3(0.0, 0.95, 0.0), wood)
	covers.append(cover)


## The plain-word prompt for the nearest untaken crouch pickup in reach, or
## empty. The meadow asks the zone's FunPass so the line lives beside the rule.
func nearest_crouch_prompt(at: Vector3) -> String:
	for item: Dictionary in pickups:
		if item.taken or not bool(item.get("crouch_only", false)) or not is_instance_valid(item.node):
			continue
		var node: Node3D = item.node
		if Vector2(at.x - node.global_position.x, at.z - node.global_position.z).length() < CROUCH_PROMPT_RADIUS:
			return CROUCH_PROMPT
	return ""


func _build_pads() -> void:
	var candidates: Array[Vector3] = []
	for fraction in [0.18, 0.46, 0.74]:
		var i := _index_at(fraction)
		if i >= 0:
			candidates.append(route_points[i])
	for point in candidates:
		# 641b: pad2 (the 0.74 mark) stood 1.9 m east of the trail at (-3, 2),
		# dead behind the market spire from the PATH5 arrival camera (qa_372
		# pad2(4) hits; still docs/qa/641b/stills/arrival/641-arrival-path5.png).
		# It now stands on the west shoulder, 1.9 m west of the same trail
		# point, in clear view of the arrival camera.
		var side := 1.9 if pads.size() % 2 == 0 else -1.9
		if pads.size() == 2:
			side = -1.9
		var at := point + Vector3(side, 0, 0)
		at.y = _ground_at(at.x, at.z)
		var node := Node3D.new()
		node.name = "PopPad%d" % pads.size()
		add_child(node)
		node.position = at
		# 464: the pad base shared the ground plane at 0.02 mm (13,408.56 cm2).
		# The visual base starts 4 mm above the ground; the node position (the
		# pop trigger) and the pad top stay as they were.
		Scenery.column(node, 0.66, 0.096, Vector3(0, 0.052, 0), Scenery.material(Color("#c9a881")), 18)
		Scenery.ring(node, 0.60, 0.045, Vector3(0, 0.12, 0), Scenery.material(Color("#fff0a6"), 1.1)).rotation.x = PI * 0.5
		Scenery.orb(node, 0.14, Vector3(0, 0.22, 0), Scenery.material(Color("#fff8cf"), 1.3))
		pads.append({"node": node, "used": false})
	pad_count = pads.size()


func _build_pots() -> void:
	for fraction in [0.28, 0.56, 0.84]:
		var i := _index_at(fraction)
		if i < 0 or pots.size() >= 3:
			continue
		var at := route_points[i] + Vector3(1.6, 0, 1.2)
		at.y = _ground_at(at.x, at.z)
		var node := Node3D.new()
		node.name = "BreakPot%d" % pots.size()
		add_child(node)
		node.position = at
		var clay := Scenery.material(Color("#b06e4e"))
		Scenery.column(node, 0.28, 0.48, Vector3(0, 0.24, 0), clay, 12)
		Scenery.ring(node, 0.27, 0.045, Vector3(0, 0.48, 0), Scenery.material(Color("#f2c18b"))).rotation.x = PI * 0.5
		var target := ZapTarget.new(Vector3(1.35, 1.1, 1.35))
		node.add_child(target)
		target.position.y = 0.42
		target.set_meta("whisk", true)  # 534: a Leafwhisk click breaks a pot too.
		target.zapped.connect(_break_pot.bind(pots.size()))
		# A pot is solid until it breaks: the child stops at its rim instead of
		# walking through it. The body is removed with the pot in _break_pot.
		var body := StaticBody3D.new()
		body.name = "PotBody"
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(0.5, 0.6, 0.5)
		shape.shape = box
		shape.position = Vector3(0, 0.3, 0)
		body.add_child(shape)
		node.add_child(body)
		pots.append({"node": node, "broken": false, "target": target, "body": body})
	pot_count = pots.size()


func _build_puffs() -> void:
	for fraction in [0.38, 0.66]:
		var i := _index_at(fraction)
		if i < 0 or puffs.size() >= 2:
			continue
		var at := route_points[i] + Vector3(-1.7, 0, 0)
		at.y = _ground_at(at.x, at.z)
		var node := Node3D.new()
		node.name = "SqueakPuff%d" % puffs.size()
		add_child(node)
		node.position = at
		Scenery.orb(node, 0.40, Vector3(0, 0.38, 0), Scenery.material(Color("#b9dd91"))).scale = Vector3(1.0, 0.92, 1.0)
		Scenery.orb(node, 0.16, Vector3(0, 0.43, 0.31), Scenery.material(Color("#f7f0d2"))).scale = Vector3(1.0, 0.7, 0.45)
		for side in [-1.0, 1.0]:
			Scenery.orb(node, 0.045, Vector3(side * 0.12, 0.52, 0.34), Scenery.material(Color("#31353d")))
		var target := ZapTarget.new(Vector3(1.15, 1.25, 1.15))
		node.add_child(target)
		target.position.y = 0.4
		target.set_meta("whisk", true)  # 534: a Leafwhisk click squeaks a puff too.
		target.zapped.connect(_squeak_puff.bind(puffs.size()))
		puffs.append({"node": node, "squeaks": 0, "target": target, "base": node.position})
	puff_count = puffs.size()


func _build_clatter() -> void:
	if route_points.size() < 5:
		return
	var at := route_points[3] + Vector3(-1.8, 0, 1.1)
	at.y = _ground_at(at.x, at.z)
	_clatter = Node3D.new()
	_clatter.name = "ClatterStack"
	add_child(_clatter)
	_clatter.position = at
	var stone := Scenery.material(Color("#c7b18d"))
	for i in 3:
		var piece := Scenery.column(_clatter, 0.25 - i * 0.025, 0.22, Vector3(0.02 * i, 0.12 + i * 0.24, 0), stone, 7)
		piece.name = "ClatterStone%d" % i
		piece.set_meta("home", piece.position)
		piece.rotation.z = 0.25 * (i - 1)


func _build_bonk_buddy() -> void:
	var index := _index_at(0.58)
	if index < 0:
		return
	var at := route_points[index] + Vector3(2.0, 0, 0.7)
	at.y = _ground_at(at.x, at.z)
	_bonk = StorybookCreature.new()
	_bonk.name = "BonkBuddy"
	add_child(_bonk)
	_bonk.setup("mossy")
	_bonk.place(at)
	_bonk.scale = Vector3.ONE * 0.72
	_bonk.rotation.y = -0.6
	_bonk_target = ZapTarget.new(Vector3(1.25, 1.2, 1.25))
	_bonk.add_child(_bonk_target)
	_bonk_target.position.y = 0.68
	_bonk_target.set_meta("cool", 0.0)
	_bonk_target.set_meta("whisk", true)  # 534: a Leafwhisk click bonks the buddy too.
	_bonk_target.zapped.connect(_bonk_buddy)


## One line per counted interaction, so a route measure can diff a 13-touch run
## against a 14-touch one and name the extra touch. Print only; no rule here.
## 343: the line is opt-in. Writing it to the QA stdout capture measured 1.2-3 ms
## on the take frame; with the switch on the diagnostic is unchanged.
func _note_touch(kind: String, node: Node3D) -> void:
	if OS.get_environment("STARLIGHT_QA_LOG_TOUCH") != "1":
		return
	var at := Vector3.ZERO
	if is_instance_valid(node):
		at = node.global_position
	var who := Vector3.ZERO
	if is_instance_valid(player):
		who = player.global_position
	print("TOUCH seq=%d zone=%s kind=%s node=%s at=(%.2f,%.2f,%.2f) t=%.2f player=(%.2f,%.2f,%.2f)" % [
		interactions, zone_id, kind, str(node.get_path()) if is_instance_valid(node) else "?",
		
		at.x, at.y, at.z, _time, who.x, who.y, who.z,
	])


func _take_pickup(index: int) -> void:
	if index < 0 or index >= pickups.size():
		return
	var item: Dictionary = pickups[index]
	if item.taken:
		return
	# 340: a crouch pickup refuses every standing take, walk-in or zap. The
	# wind puff still only nudges and never calls here.
	if bool(item.get("crouch_only", false)) and is_instance_valid(player) and not player.crouching:
		return
	item.taken = true
	if save != null and item.has("key"):
		# 508: written the moment the orb is taken, so an abrupt exit (Alt+F4)
		# keeps exactly the orb the HUD has already counted.
		save.orbs[item.key] = true
		save.write()
	interactions += 1
	interaction_times.append(_time)
	if _time - _last_take_time <= STREAK_WINDOW:
		streak += 1
	else:
		streak = 1
	_last_take_time = _time
	last_streak = maxi(last_streak, streak)
	taken_count += 1
	var node: Node3D = item.node
	_note_touch("pickup", node)
	var at: Vector3 = node.global_position
	pickup_answer(at, item.big, streak)
	_take_flash(at, streak)
	prize_taken.emit(at, item.big, streak, taken_count)
	# 634: the warm pickup arrival plays on the zone's own sound node (same
	# effects player as the 628 shots), in addition to the quiet FunAudio chime.
	var zone_sound := get_tree().get_first_node_in_group("adventure_sound") if is_inside_tree() else null
	if zone_sound != null and zone_sound.has_method("effect"):
		zone_sound.effect("pickup")
	if taken_count % MILESTONE_EVERY == 0:
		milestone.emit(taken_count)
	_tween_pop(node)
	if is_instance_valid(item.target):
		item.target.set_deferred("collision_layer", 0)


## Piece 229: the answer a pickup gives, in one place. The dropped bundle is
## lifted by a held hand instead of by walking into it, and it must answer
## exactly like the pickups beside it — the same tone, the same spark and the
## same camera kick — so this is the one function both callers run.
## 331: a take now chimes rising, flashes, scatters more sparkles and lifts the
## camera kick a little with the streak; `combo` 1 is the old single take.
func pickup_answer(at: Vector3, big := false, combo := 1) -> void:
	var level := clampi(combo, 1, STREAK_CAP)
	var notes: Array = CHIME_NOTES
	if big:
		notes = CHIME_BIG_NOTES
	if combo >= STREAK_FLOURISH_EVERY:
		notes = CHIME_STREAK_NOTES
	_play_chime(notes, at, 1.0 + float(level - 1) * 0.05)
	_burst(at, Color("#ffe58c"), 18 + level * 3, 1.0 + 0.12 * float(level - 1))
	if is_instance_valid(player):
		player.fun_feedback((0.45 if big else 0.25) + 0.05 * float(level - 1), "pickup")
	feedback_count += 1


## 331: one bright flash per take, pooled. It matches the orb colour and swells
## faster for a streak, then fades out through the material's own transparency.
func _take_flash(at: Vector3, combo: int) -> void:
	if OS.get_environment("STARLIGHT_QA_NO_TAKE_FLASH") == "1" or _flash_slots.is_empty():
		return
	var slot: MeshInstance3D = _flash_slots[_flash_next % _flash_slots.size()]
	_flash_next += 1
	if not is_instance_valid(slot):
		return
	if slot.has_meta("tw"):
		var old = slot.get_meta("tw")
		if old is Tween and old.is_valid():
			old.kill()
	slot.global_position = at
	slot.scale = Vector3.ONE * 0.35
	slot.transparency = 0.0
	slot.visible = true
	var grow := 1.15 + 0.16 * float(clampi(combo, 1, STREAK_CAP))
	var tween := slot.create_tween()
	slot.set_meta("tw", tween)
	tween.set_parallel(true)
	tween.tween_property(slot, "scale", Vector3.ONE * grow, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(slot, "transparency", 1.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(func() -> void:
		if is_instance_valid(slot):
			slot.visible = false
			slot.scale = Vector3.ONE
			slot.transparency = 0.0
	)


## 331: the deliberate direction nudge. It only fires when the child has stood
## still for GUIDE_IDLE seconds, and is a low drift of sparkles toward the next
## untaken orb, or the open portal / dark lantern when the orbs are gone. It is
## never a sky marker and it fades by itself, so it cannot nag.
func _mind_guide(delta: float) -> void:
	if not is_instance_valid(player) or not player.active:
		_still_time = 0.0
		return
	_guide_cooldown = maxf(0.0, _guide_cooldown - delta)
	if player.get("reduced_motion") == true:
		_still_time = 0.0
		return
	var moving := Vector2(player.velocity.x, player.velocity.z).length()
	if moving > 0.35 or not player.is_on_floor():
		_still_time = 0.0
		return
	_still_time += delta
	if _still_time < GUIDE_IDLE or _guide_cooldown > 0.0:
		return
	var target := _guide_target()
	if target == Vector3.INF:
		_still_time = 0.0
		return
	_emit_guide(target)
	_still_time = 0.0
	_guide_cooldown = GUIDE_COOLDOWN


func _guide_target() -> Vector3:
	var origin: Vector3 = player.global_position
	var best := Vector3.INF
	var best_d := 1.0e9
	for item in pickups:
		if item.taken or not is_instance_valid(item.node):
			continue
		var at: Vector3 = item.node.global_position
		var d := at.distance_to(origin)
		if d >= 1.8 and d < best_d:
			best_d = d
			best = at
	if best != Vector3.INF and best_d <= GUIDE_RANGE:
		return best
	var island := get_parent()
	if island != null:
		var portals = island.get("portals")
		if portals is Array:
			for portal in portals:
				if not is_instance_valid(portal) or bool(portal.get_meta("locked", true)):
					continue
				var at: Vector3 = portal.global_position + Vector3.UP * 1.9
				var d := at.distance_to(origin)
				if d < best_d:
					best_d = d
					best = at
		var lantern = island.get("zone_lantern")
		if is_instance_valid(lantern) and not lantern.is_lantern_lit():
			var at: Vector3 = lantern.global_position + Vector3.UP * 1.6
			var d := at.distance_to(origin)
			if d < best_d:
				best_d = d
				best = at
	return best


func _emit_guide(target: Vector3) -> void:
	if not is_instance_valid(guide_particles):
		return
	var origin: Vector3 = player.global_position
	var flat := Vector3(target.x - origin.x, 0.0, target.z - origin.z)
	if flat.length() < 0.5:
		return
	var dir := flat.normalized()
	var start := origin + dir * 1.1 + Vector3.UP * 0.55
	guide_particles.global_position = start
	guide_particles.direction = Vector3(dir.x, 0.10, dir.z).normalized()
	guide_particles.visible = true
	guide_particles.restart()
	guide_particles.emitting = true
	guide_pulses += 1
	var stream := _chime_stream(GUIDE_NOTES)
	if is_instance_valid(audio) and stream != null:
		audio.stream = stream
		audio.pitch_scale = 1.0
		audio.volume_db = -9.0
		audio.global_position = start
		audio.play()
		sound_plays += 1
		last_sound = "fun-guide-chime notes=1046.5,1318.51 pitch=1.00 dur=%.3f gain=-9.0 player=FunAudio" % stream.get_length()
		if sound_log.size() < 16:
			sound_log.append(last_sound)


## 331: a rising chime made of short overlapping sine notes. Three notes for a
## normal take, three lower notes for a big one, five bright notes on every third
## streak take, and a soft two-note guide. All cached, so a take reuses its
## stream and only changes the pitch scale.
func _chime_stream(notes: Array) -> AudioStreamWAV:
	var key := "chime:%s" % str(notes)
	if _tones.has(key):
		return _tones[key]
	var step := 0.055 if notes.size() > 2 else 0.11
	var note_len := 0.18 if notes.size() > 2 else 0.24
	var length := step * float(notes.size() - 1) + note_len + 0.06
	var frames := maxi(1, roundi(length * BASE_RATE))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for frame in frames:
		var t := float(frame) / BASE_RATE
		var sample := 0.0
		for i in notes.size():
			var local := t - step * float(i)
			if local < 0.0 or local > note_len:
				continue
			var env := sin(PI * local / note_len) * exp(-local * 5.5)
			var f := float(notes[i])
			# 634: the octave harmonic was the one bright edge in the pickup
			# chime (notes reach 2637 Hz); cut it from 0.16 to 0.04.
			sample += (sin(TAU * f * local) * 0.72 + sin(TAU * f * 2.0 * local) * 0.04) * env
		sample = clampf(sample * 0.42, -1.0, 1.0)
		bytes.encode_s16(frame * 2, roundi(sample * 19000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = BASE_RATE
	stream.data = bytes
	_tones[key] = stream
	return stream


func _play_chime(notes: Array, at: Vector3, pitch := 1.0) -> void:
	if not is_instance_valid(audio):
		return
	var stream := _chime_stream(notes)
	# 634: the chime is a quiet sparkle over the warm pickup clip now; it was
	# played at -1.5 dB (buffer peak -12 dBFS) and is now at -4.5 dB.
	var gain_db := -3.0 if notes == MILESTONE_NOTES else -4.5
	audio.stream = stream
	audio.pitch_scale = pitch
	audio.volume_db = gain_db
	audio.global_position = at
	audio.play()
	sound_plays += 1
	var names: Array[String] = []
	for note in notes:
		names.append("%.1f" % float(note))
	last_sound = "fun-chime notes=%s pitch=%.2f dur=%.3f gain=%.1f player=FunAudio" % [
		",".join(names), pitch, stream.get_length(), gain_db,
	]
	if sound_log.size() < 16:
		sound_log.append(last_sound)


func _pop_pad(index: int) -> void:
	if index < 0 or index >= pads.size():
		return
	var pad: Dictionary = pads[index]
	if pad.used:
		return
	pad.used = true
	interactions += 1
	interaction_times.append(_time)
	var node: Node3D = pad.node
	_note_touch("pad", node)
	_play(180.0, node.global_position, 0.20, 0.0)
	_burst(node.global_position + Vector3.UP * 0.25, Color("#c9f0a0"))
	node.scale = Vector3(1.12, 0.72, 1.12)
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(player):
		player.fun_feedback(0.42, "land")
	feedback_count += 1


func _break_pot(index: int) -> void:
	if index < 0 or index >= pots.size():
		return
	var pot: Dictionary = pots[index]
	if pot.broken:
		return
	pot.broken = true
	interactions += 1
	interaction_times.append(_time)
	var node: Node3D = pot.node
	_note_touch("pot", node)
	_play(130.0, node.global_position, 0.24, 0.35)
	_burst(node.global_position + Vector3.UP * 0.38, Color("#d9a06f"))
	var tween := node.create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3(0.2, 0.2, 0.2), 0.18)
	tween.tween_property(node, "position", node.position + Vector3(1.0, 0.1, 0.4), 0.22)
	tween.chain().tween_callback(node.hide)
	if is_instance_valid(pot.target):
		pot.target.set_deferred("collision_layer", 0)
	if is_instance_valid(pot.get("body")):
		pot["body"].set_deferred("collision_layer", 0)
	if is_instance_valid(player):
		player.fun_feedback(0.40, "hit")
	feedback_count += 1


func _squeak_puff(index: int) -> void:
	if index < 0 or index >= puffs.size():
		return
	var puff: Dictionary = puffs[index]
	puff.squeaks += 1
	interactions += 1
	interaction_times.append(_time)
	var node: Node3D = puff.node
	_note_touch("puff", node)
	_play(980.0 + float(puff.squeaks % 3) * 120.0, node.global_position, 0.13, -2.0)
	_burst(node.global_position + Vector3.UP * 0.35, Color("#d7f0b0"))
	var tween := node.create_tween()
	tween.tween_property(node, "scale", Vector3(1.22, 0.68, 1.22), 0.07)
	tween.tween_property(node, "scale", Vector3.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(player):
		player.fun_feedback(0.34, "hit")
	feedback_count += 1


func _topple_clatter() -> void:
	if _clatter_done or not is_instance_valid(_clatter):
		return
	_clatter_done = true
	clatter_count += 1
	interactions += 1
	interaction_times.append(_time)
	_note_touch("clatter", _clatter)
	_play(95.0, _clatter.global_position, 0.24, 0.55)
	_burst(_clatter.global_position + Vector3.UP * 0.35, Color("#d7c4a3"))
	var pieces := _clatter.get_children()
	for i in pieces.size():
		var piece := pieces[i] as Node3D
		if piece == null:
			continue
		var tween := piece.create_tween()
		tween.set_parallel(true)
		tween.tween_property(piece, "position", piece.position + Vector3(0.55 * (i - 1), -0.22 + i * 0.04, 0.34), 0.38).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		tween.tween_property(piece, "rotation:z", 1.25 * (i - 1), 0.36)
	if is_instance_valid(player):
		player.fun_feedback(0.5, "clatter")
	feedback_count += 1


func _bonk_buddy() -> void:
	if not is_instance_valid(_bonk) or _bonk_target == null:
		return
	bonk_count += 1
	interactions += 1
	interaction_times.append(_time)
	_note_touch("bonk", _bonk)
	_bonk.react("scared", 0.9)
	_play(170.0, _bonk.global_position + Vector3.UP * 0.8, 0.22, 0.18)
	_burst(_bonk.global_position + Vector3.UP * 0.85, Color("#ffe6a1"))
	var tween := _bonk.create_tween()
	tween.tween_property(_bonk, "scale", Vector3(1.08, 0.78, 1.08), 0.08)
	tween.tween_property(_bonk, "scale", Vector3.ONE * 0.72, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	narrated.emit(["fun-bonk-giggle", "Bonk! The little moss puff wobbles, then giggles."])
	if is_instance_valid(player):
		player.fun_feedback(0.58, "bonk")
	feedback_count += 1
	_bonk_target.set_meta("cool", 1.1)
	_bonk_target.set_deferred("collision_layer", 0)
	get_tree().create_timer(1.1).timeout.connect(func() -> void:
		if is_instance_valid(_bonk):
			_bonk.react("happy", 1.4)
		if is_instance_valid(_bonk_target):
			_bonk_target.set_meta("cool", 0.0)
			_bonk_target.set_deferred("collision_layer", 2)
	)


## 287: a puff reaches this zone's loose props. Pickups bounce, pots rock, the
## squeak puffs squish and the stone stack rattles; nothing breaks and nothing
## is taken, so a puff is never a cheaper zap. Returns how many things moved.
func puff_blast(origin: Vector3, dir: Vector3, reach: float, half: float) -> int:
	var found := 0
	var cos_half := cos(half)
	for item in pickups:
		if item.taken or not is_instance_valid(item.node):
			continue
		if not _in_puff(item.node.global_position - origin, dir, reach, cos_half):
			continue
		_wind_nudge(item.node, 0.22)
		found += 1
	for item in pots:
		if item.broken or not is_instance_valid(item.node):
			continue
		if not _in_puff(item.node.global_position - origin, dir, reach, cos_half):
			continue
		_wind_nudge(item.node, 0.10)
		found += 1
	for item in puffs:
		if not is_instance_valid(item.node):
			continue
		if not _in_puff(item.node.global_position - origin, dir, reach, cos_half):
			continue
		_wind_nudge(item.node, 0.26)
		found += 1
	if is_instance_valid(_clatter) and not _clatter_done:
		if _in_puff(_clatter.global_position - origin, dir, reach, cos_half):
			_topple_clatter()
			found += 1
	return found


func _in_puff(offset: Vector3, dir: Vector3, reach: float, cos_half: float) -> bool:
	var distance := offset.length()
	if distance <= 1.6:
		return true
	if distance > reach:
		return false
	return offset.normalized().dot(dir) >= cos_half


## A short sway away from the gust, then back: it shows the wind reached the
## prop without moving anything out of reach or changing what it is.
func _wind_nudge(node: Node3D, amount: float) -> void:
	if not is_instance_valid(node):
		return
	var tween := node.create_tween()
	tween.tween_property(node, "rotation:z", amount, 0.12)
	tween.tween_property(node, "rotation:z", -amount * 0.4, 0.16)
	tween.tween_property(node, "rotation:z", 0.0, 0.20)


func _on_landed() -> void:
	if not is_instance_valid(player) or _landing_cooldown > 0.0:
		return
	_landing_cooldown = 0.18
	if not player.reduced_motion:
		_burst(player.global_position + Vector3.UP * 0.08, Color("#d9c9a3"), 8)
	_play(120.0, player.global_position, 0.12, 0.25)


func _on_wall(_normal: Vector3) -> void:
	if not is_instance_valid(player):
		return
	_play(105.0, player.global_position, 0.16, 0.35)
	_burst(player.global_position + Vector3.UP * 0.55, Color("#e4d6bb"), 7)


func _on_zap() -> void:
	if not is_instance_valid(player):
		return
	if is_instance_valid(player.current_target) or player.aim.is_colliding():
		var at := player.aim.get_collision_point() if player.aim.is_colliding() else player.camera.global_position
		# 634: soft low answer replaces the 760 Hz blip (see _zap_tick_stream).
		if is_instance_valid(audio):
			var tick := _zap_tick_stream()
			audio.stream = tick
			audio.pitch_scale = 1.0
			audio.volume_db = 0.0
			audio.global_position = at
			audio.play()
			sound_plays += 1
			last_sound = "fun-zap-tick dur=%.3f gain=0.0 player=FunAudio" % tick.get_length()
			if sound_log.size() < 16:
				sound_log.append(last_sound)
		player.fun_feedback(0.18, "zap")
		feedback_count += 1


## 331: the orb now snaps: a scale overshoot with a small turn, the same 0.9 m
## rise (so the reach probe's pop threshold still measures the same pop), then a
## quick pinch out and hide before the portal trigger can fire.
func _tween_pop(node: Node3D) -> void:
	var start_pos := node.position
	var tween := node.create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3(1.58, 1.46, 1.58), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position", start_pos + Vector3.UP * 0.9, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "rotation:y", node.rotation.y + 2.4, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(node, "scale", Vector3(0.01, 0.01, 0.01), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(node.hide)


## 634: the zap answer. Before: `_on_zap` played a 760 Hz blip built by
## `_tone(760, 0.10, -4.0)`: peak -4.7 dBFS, K50 -7.3 dBFS, 11 ms attack,
## a 6 dB sample step above its own peak, 4.9% of its energy above 4 kHz —
## the loudest and sharpest sound in the game, and it played on every hit.
## Now a 628-style soft low answer: 220 -> 165 Hz body, 36 ms raised-cosine
## onset, tau 75 ms, low-passed air, 5 ms edge fade, peak -24.0 dBFS.
func _zap_tick_stream() -> AudioStreamWAV:
	if _tones.has("zap_tick"):
		return _tones["zap_tick"]
	var length := 0.26
	var attack := 0.036
	var tau := 0.075
	var fade_len := 0.080
	var count := roundi(length * BASE_RATE)
	var random := RandomNumberGenerator.new()
	random.seed = 63403
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var lp1 := 0.0
	var lp2 := 0.0
	var smooth := 0.0
	for i in count:
		var time := float(i) / BASE_RATE
		phase += TAU * lerpf(220.0, 164.8, time / length) / BASE_RATE
		var env := 0.0
		if time < attack:
			env = 0.5 - 0.5 * cos(PI * time / attack)
		else:
			env = exp(-(time - attack) / tau)
		var tail := 1.0
		if time > length - fade_len:
			tail = 0.5 + 0.5 * cos(PI * (time - (length - fade_len)) / fade_len)
		var body := sin(phase) * 0.88 + sin(phase * 1.5) * 0.06 + sin(phase * 2.0) * 0.03
		lp1 = lerpf(lp1, random.randf_range(-1.0, 1.0), 0.10)
		lp2 = lerpf(lp2, lp1, 0.10)
		var value := (body + lp2 * 0.14) * env * tail
		smooth = lerpf(smooth, value, 0.14)
		samples[i] = smooth
	var edge := maxi(1, roundi(0.005 * BASE_RATE))
	for i in edge:
		var w := 0.5 - 0.5 * cos(PI * float(i) / float(edge))
		samples[i] *= w
		samples[count - 1 - i] *= w
	var peak := 0.0
	for s in samples:
		peak = maxf(peak, absf(s))
	var scale := db_to_linear(-24.0) / maxf(peak, 1e-6)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, roundi(clampf(samples[i] * scale, -1.0, 1.0) * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = BASE_RATE
	stream.data = bytes
	_tones["zap_tick"] = stream
	return stream


func _play(frequency: float, at: Vector3, length: float, noise: float) -> void:
	if not is_instance_valid(audio):
		return
	var key := "%.1f|%.3f|%.3f" % [frequency, length, noise]
	if not _tones.has(key):
		_tones[key] = _tone(frequency, length, noise)
	audio.stream = _tones[key]
	audio.pitch_scale = 1.0
	audio.volume_db = 0.0
	audio.global_position = at
	audio.play()


func _tone(frequency: float, length: float, noise: float) -> AudioStreamWAV:
	var frames := maxi(1, roundi(length * BASE_RATE))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	var random := RandomNumberGenerator.new()
	random.seed = int(frequency * 13.0 + length * 1000.0)
	for frame in frames:
		var t := float(frame) / BASE_RATE
		var envelope := sin(PI * t / length) * exp(-t * 6.0)
		var wave := sin(TAU * frequency * t) * 0.7 + sin(TAU * frequency * 1.5 * t) * 0.2
		var sample := lerpf(wave, random.randf_range(-1.0, 1.0), noise) * envelope * 0.42
		bytes.encode_s16(frame * 2, roundi(clampf(sample, -1.0, 1.0) * 19000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = BASE_RATE
	stream.data = bytes
	return stream


func _ground_at(x: float, z: float) -> float:
	if ground.is_valid():
		return float(ground.call(x, z))
	return 0.0


func _near_station(point: Vector3, radius: float) -> bool:
	for station: Dictionary in definition.get("stations", []):
		var at := AdventureContent.vec(station.get("at", [0, 0, 0]))
		if Vector2(point.x - at.x, point.z - at.z).length() < radius:
			return true
	return false


func _index_at(fraction: float) -> int:
	if route_points.is_empty():
		return -1
	return clampi(roundi((route_points.size() - 1) * fraction), 0, route_points.size() - 1)


func _burst(at: Vector3, color: Color, amount := 18, boost := 1.0) -> void:
	if not is_instance_valid(burst):
		return
	burst.color = color
	burst.amount = clampi(amount, 7, 40)
	burst.initial_velocity_min = 0.9 * boost
	burst.initial_velocity_max = 2.7 * boost
	burst.scale_amount_max = 0.95 * boost
	burst.global_position = at
	burst.visible = true
	burst.restart()
	burst.emitting = true


func density() -> Dictionary:
	return {
		"zone": zone_id,
		"route_points": route_points.size(),
		"pickups": pickup_count,
		"pads": pad_count,
		"pots": pot_count,
		"puffs": puff_count,
		"clatter": 1 if is_instance_valid(_clatter) else 0,
		"bonk": 1 if is_instance_valid(_bonk) else 0,
		"interactions": interactions,
	}
