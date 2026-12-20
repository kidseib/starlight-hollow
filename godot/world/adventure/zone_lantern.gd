class_name ZoneLantern
extends Node3D

## The story's one job, once per zone: a dark standing lantern beside the way
## out. Hold the zap on it until it catches, and the way to the next zone opens:
## the next island's arch in the Meadow loses its thicket, the night pulls back
## a little around the child, and the zone's owner says one short line.
##
## It is the same verb as the Meadow's chapter-2 lantern (aim, hold, catch), the
## same one-line caption channel, and one story flag per zone. Nothing here is a
## quest panel: the lantern is the door, and its light is the reward.

signal lit(zone: String, line: Array)
## 331: emitted after every relight. `opened` lists destinations whose arch
## opened in this island; `hold` is true only when the child completed the real
## aim-and-hold, so direct QA `_pay()` calls keep their camera and timing.
signal relit_beat(zone: String, opened: Array, hold: bool)
signal near(zone: String)
signal eater_state(dark: bool)

const HOLD_TIME := 1.1
const ASK_RADIUS := 6.5
const REACH := 2.4

var host
var zone := ""
var next_zone := ""
var line: Array = []
var leave_line: Array = []
var spot := Vector3.ZERO

var paper: MeshInstance3D
var ember: MeshInstance3D
var glow: OmniLight3D
var halo: MeshInstance3D
var pool: MeshInstance3D
var pool_mat: StandardMaterial3D
var pool_in: MeshInstance3D
var pool_in_mat: StandardMaterial3D
var target: ZapTarget
var flash_ring: MeshInstance3D
var ring_mat: StandardMaterial3D
var relight_burst: CPUParticles3D
var relights := 0
var _ring_t := -1.0
var dark_paper: StandardMaterial3D
var warm_paper: StandardMaterial3D
var dark_ember: StandardMaterial3D
var warm_ember: StandardMaterial3D

var is_lit := false
# The night's pull-back is small on the fog scale (0.000350 -> 0.000329), so the
# lantern pays the child in light they can see: a warm pool on the ground that
# grows out from the post over one second and then settles (piece 177).
const POOL_SECONDS := 1.0
const POOL_RADIUS := 2.4
const POOL_ALPHA := 0.34
## 474: optional visual-only keeper beside the story lantern in Meadow, Grove and Hollow.
var moss_keeper: Node3D
var moss_home := Vector3.ZERO
var pool_t := 0.0
var hold := 0.0
var clock := 0.0
var pulse := 0.0
var flare := 0.0
var asked := false


func setup(owner_host, zone_id: String, at: Vector3, next_id: String, light_line: Array, leave: Array) -> void:
	host = owner_host
	zone = zone_id
	next_zone = next_id
	line = light_line
	leave_line = leave
	spot = at
	position = at


func _ready() -> void:
	is_lit = bool(host.checkpoint.story.get("lantern-" + zone, false)) if host != null else false
	_build()
	_apply_state(false)
	eater_state.emit(not is_lit)


func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)


func _build() -> void:
	position = Vector3(spot.x, _ground(spot.x, spot.z), spot.z)
	var wood := Scenery.material(Color("#6b4a34"))
	var brass := Scenery.material(Color("#a67c46"), 0.05)
	Scenery.column(self, 0.09, 1.92, Vector3(0, 0.96, 0), wood, 7)
	Scenery.ring(self, 0.30, 0.035, Vector3(0, 0.05, 0), brass)
	# A wide squat body, so the dark state reads as "a lantern with no light in
	# it" rather than a post with a bead on top.
	dark_paper = Scenery.material(Color("#5c4736"), 0.02)
	warm_paper = Scenery.material(Color("#ffd08a"), 1.35)
	paper = Scenery.orb(self, 0.34, Vector3(0, 1.72, 0), dark_paper)
	paper.scale = Vector3(1.0, 1.12, 1.0)
	paper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dark_ember = Scenery.material(Color("#6f5a7d"), 0.55)
	warm_ember = Scenery.material(Color("#ffe6a6"), 1.8)
	ember = Scenery.orb(self, 0.11, Vector3(0, 1.72, 0), dark_ember)
	ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var angle := TAU * float(i) / 4.0
		Scenery.box(self, Vector3(0.032, 0.80, 0.032), Vector3(cos(angle) * 0.34, 1.72, sin(angle) * 0.34), brass)
	Scenery.column(self, 0.40, 0.07, Vector3(0, 1.98, 0), brass, 10)
	Scenery.column(self, 0.14, 0.08, Vector3(0, 2.06, 0), brass, 6)
	halo = Scenery.ring(self, 0.62, 0.03, Vector3(0, 1.72, 0), Scenery.material(Color("#ffe6a8"), 0.5))
	halo.rotation.x = PI * 0.5
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A flat, unshaded disc on the ground: it reads at any time of day because it
	# adds its own warm colour, and it costs one draw.
	pool_mat = StandardMaterial3D.new()
	pool_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pool_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pool_mat.albedo_color = Color(1.0, 0.82, 0.52, 0.0)
	pool = Scenery.column(self, POOL_RADIUS, 0.012, Vector3(0, 0.04, 0), pool_mat, 24)
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A second, smaller and brighter disc makes the light fall away in one soft
	# step instead of ending on a hard rim of grass.
	pool_in_mat = StandardMaterial3D.new()
	pool_in_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pool_in_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pool_in_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	pool_in_mat.albedo_color = Color(1.0, 0.86, 0.60, 0.0)
	pool_in = Scenery.column(self, POOL_RADIUS * 0.52, 0.014, Vector3(0, 0.045, 0), pool_in_mat, 20)
	pool_in.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Both discs stay visible with zero alpha instead of being switched on at the
	# relight: piece 178 measured a 270-327 ms spike on the first frame after the
	# zap in three runs of three, and that is a first draw, not the light itself.
	glow = OmniLight3D.new()
	glow.light_color = Color("#ffd489")
	glow.light_energy = 0.0
	glow.omni_range = 6.0
	glow.shadow_enabled = false
	glow.position = Vector3(0, 1.72, 0)
	add_child(glow)
	target = ZapTarget.new(Vector3(1.6, 1.9, 1.6))
	add_child(target)
	target.position = Vector3(0, 1.72, 0)
	_build_relight_fx()


## 331: the relight's growing ring and sparkle burst are built once, hidden,
## and reused. First draw is paid inside the boot warmup, not on the relight.
func _build_relight_fx() -> void:
	ring_mat = StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	ring_mat.albedo_color = Color(1.0, 0.86, 0.54, 0.85)
	ring_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	flash_ring = Scenery.ring(self, 0.72, 0.055, Vector3(0, 1.72, 0), ring_mat)
	flash_ring.rotation.x = PI * 0.5
	flash_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flash_ring.visible = false
	relight_burst = CPUParticles3D.new()
	relight_burst.name = "RelightBurst"
	relight_burst.amount = 20
	relight_burst.lifetime = 0.85
	relight_burst.one_shot = true
	relight_burst.explosiveness = 0.95
	relight_burst.local_coords = false
	relight_burst.direction = Vector3.UP
	relight_burst.spread = 70.0
	relight_burst.initial_velocity_min = 0.9
	relight_burst.initial_velocity_max = 2.3
	relight_burst.gravity = Vector3(0, -2.8, 0)
	relight_burst.scale_amount_min = 0.35
	relight_burst.scale_amount_max = 0.85
	relight_burst.color = Color("#ffe9b0")
	var mote := SphereMesh.new()
	mote.radius = 0.045
	mote.height = 0.09
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#ffe9b0"), 1.8)
	relight_burst.mesh = mote
	relight_burst.position = Vector3(0, 1.72, 0)
	add_child(relight_burst)
	relight_burst.visible = false
	relight_burst.emitting = false
	relight_burst.finished.connect(func() -> void:
		if is_instance_valid(relight_burst):
			relight_burst.visible = false
			relight_burst.emitting = false
	)


func _apply_state(flash: bool) -> void:
	if is_lit:
		paper.material_override = warm_paper
		ember.material_override = warm_ember
		glow.light_energy = 0.85 if flash else 0.62
		halo.visible = true
		if pool != null:
			# A save that loads this zone already lit shows the settled pool, not
			# a second bloom.
			pool_t = 0.0 if flash else 1.0
			_apply_pool()
	else:
		paper.material_override = dark_paper
		ember.material_override = dark_ember
		glow.light_energy = 0.0
		halo.visible = false
		if pool != null:
			pool_t = 0.0
			_apply_pool()


func _apply_pool() -> void:
	if pool == null or pool_mat == null:
		return
	var grown := smoothstep(0.0, 1.0, pool_t)
	var width := 0.22 + 0.78 * grown
	pool.scale = Vector3(width, 1.0, width)
	if pool_in != null:
		pool_in.scale = Vector3(width, 1.0, width)
	# Brightest just as it spreads, then a little calmer, so the beat reads as an
	# arrival of light rather than a lamp switching on.
	var alpha := POOL_ALPHA * grown * (1.0 - 0.25 * grown)
	pool_mat.albedo_color = Color(1.0, 0.82, 0.52, alpha * 0.62)
	if pool_in_mat != null:
		pool_in_mat.albedo_color = Color(1.0, 0.86, 0.60, alpha * 0.95)


func tick(delta: float, child: Node3D) -> void:
	if host == null or not is_instance_valid(child):
		return
	clock += delta
	flare = maxf(0.0, flare - delta * 0.9)
	if is_instance_valid(moss_keeper):
		# A slow, cheap idle: a small side sway and a gentle breath rise. Holds
		# still under reduced motion. No new material, light or draw.
		var still: bool = child != null and bool(child.get("reduced_motion"))
		moss_keeper.rotation.z = 0.0 if still else sin(clock * 1.15) * 0.035
		moss_keeper.position.y = moss_home.y + (0.0 if still else sin(clock * 1.8 + 0.4) * 0.012)
	if is_lit:
		pulse = 0.5 + 0.5 * sin(clock * 1.4)
		glow.light_energy = 0.62 + pulse * 0.12 + flare * 1.6
		glow.omni_range = 6.0 + flare * 3.5
		halo.scale = Vector3.ONE * (1.0 + flare * 0.55)
		if _ring_t >= 0.0 and is_instance_valid(flash_ring):
			_ring_t += delta / 0.85
			var k := clampf(_ring_t, 0.0, 1.0)
			var s := 0.45 + 1.85 * (1.0 - pow(1.0 - k, 2.0))
			flash_ring.scale = Vector3(s, s, s)
			ring_mat.albedo_color = Color(1.0, 0.86, 0.54, (1.0 - k) * 0.85)
			if k >= 1.0:
				_ring_t = -1.0
				flash_ring.visible = false
		if pool_t < 1.0:
			pool_t = minf(1.0, pool_t + delta / POOL_SECONDS)
			_apply_pool()
		return
	var gap := child.global_position.distance_to(global_position + Vector3(0, 1.72, 0))
	# A dark lantern breathes a little so a child can see it is a thing to touch.
	if gap < ASK_RADIUS:
		var dim := 0.18 + 0.10 * sin(clock * 1.8)
		var cool := ember.material_override as StandardMaterial3D
		if cool != null:
			cool.emission_enabled = true
			cool.emission = Color("#8f7bb8")
			cool.emission_energy_multiplier = dim
		if not asked:
			asked = true
			near.emit(zone)
	_hold_step(delta, child)


func _hold_step(delta: float, child) -> void:
	if not is_instance_valid(target):
		return
	var aiming := false
	if child.get("aim") != null:
		var ray: RayCast3D = child.get("aim")
		aiming = ray.is_colliding() and ray.get_collider() == target
	var pressing := Input.is_action_pressed("zap")
	if child.has_method("zap_held"):
		pressing = bool(child.zap_held())
	if child.get("using_whisk") == true:
		pressing = false
	if aiming and pressing:
		hold = minf(1.0, hold + delta / HOLD_TIME)
	else:
		hold = maxf(0.0, hold - delta * 1.6)
	if is_instance_valid(glow):
		glow.light_energy = hold * 1.05
	var warm := ember.material_override as StandardMaterial3D
	if warm != null:
		warm.emission_energy_multiplier = 0.18 + hold * 2.2
	if hold >= 1.0:
		_pay(true)


## 331: `with_hold` is true only from the real hold. It still fires the flash,
## ring, burst, sound and portal pulse on direct calls, but only a real hold
## asks the camera to stay on the lantern for a beat.
func _pay(with_hold := false) -> void:
	if is_lit:
		return
	is_lit = true
	relights += 1
	hold = 1.0
	flare = 1.0
	pool_t = 0.0
	var child = get_tree().get_first_node_in_group("explorer")
	var still: bool = child != null and bool(child.get("reduced_motion"))
	if not still and is_instance_valid(flash_ring):
		_ring_t = 0.0
		flash_ring.scale = Vector3.ONE * 0.45
		ring_mat.albedo_color = Color(1.0, 0.86, 0.54, 0.85)
		flash_ring.visible = true
	if not still and is_instance_valid(relight_burst):
		relight_burst.visible = true
		relight_burst.restart()
		relight_burst.emitting = true
	if pool != null:
		_apply_pool()
	host.checkpoint.story["lantern-" + zone] = true
	if not next_zone.is_empty():
		host.checkpoint.lantern_ways[next_zone] = true
	host.checkpoint.write()
	_apply_state(true)
	eater_state.emit(false)
	# The night pulls back where the child can see it: the island's own hour is
	# re-applied so fog and ambient move to their new measured values.
	if is_instance_valid(host.hour):
		host.hour.apply_hour(host.hour.hour_key, false)
	var opened: Array = host.refresh_portals()
	lit.emit(zone, line)
	relit_beat.emit(zone, opened, with_hold)


func is_lantern_lit() -> bool:
	return is_lit


func point() -> Vector3:
	return spot


func owner_line() -> Array:
	return line


func leaving_line() -> Array:
	return leave_line
