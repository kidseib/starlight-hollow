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
var target: ZapTarget
var dark_paper: StandardMaterial3D
var warm_paper: StandardMaterial3D
var dark_ember: StandardMaterial3D
var warm_ember: StandardMaterial3D

var is_lit := false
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


func _apply_state(flash: bool) -> void:
	if is_lit:
		paper.material_override = warm_paper
		ember.material_override = warm_ember
		glow.light_energy = 0.85 if flash else 0.62
		halo.visible = true
	else:
		paper.material_override = dark_paper
		ember.material_override = dark_ember
		glow.light_energy = 0.0
		halo.visible = false


func tick(delta: float, child: Node3D) -> void:
	if host == null or not is_instance_valid(child):
		return
	clock += delta
	flare = maxf(0.0, flare - delta * 0.9)
	if is_lit:
		pulse = 0.5 + 0.5 * sin(clock * 1.4)
		glow.light_energy = 0.62 + pulse * 0.12 + flare * 1.1
		halo.scale = Vector3.ONE * (1.0 + flare * 0.3)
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
		_pay()


func _pay() -> void:
	if is_lit:
		return
	is_lit = true
	hold = 1.0
	flare = 1.0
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
	host.refresh_portals()
	lit.emit(zone, line)


func is_lantern_lit() -> bool:
	return is_lit


func point() -> Vector3:
	return spot


func owner_line() -> Array:
	return line


func leaving_line() -> Array:
	return leave_line
