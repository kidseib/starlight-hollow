class_name ReturnLantern
extends Node3D

## A small standing lantern that exists only after the Star Lantern wakes.
##
## One per opening zone, just off the path the child already walks. Built at
## boot and hidden, so the mesh and its material are warm before the child can
## see them; the flag only turns the light on. It answers once per visit: it
## swells, and it says its one line through the normal caption path. No save
## key and no reward: the reason to come back is that the place changed.

signal spoke(line: Array)

const REACH := 2.4
const NEAR := 8.0

var spot := Vector3.ZERO
var glass: MeshInstance3D
var halo: MeshInstance3D
var lamp: OmniLight3D
var lit := false
var gate := false
var reached := false
var flare := 0.0
var clock := 0.0
var probe_clock := 0.0
var line: Array = []


func setup(at: Vector3, caption: Array) -> void:
	spot = at
	line = caption
	position = at
	var dark := Scenery.material(Color("#6b4a34"), 0.0)
	var brass := Scenery.material(Color("#a67c46"), 0.05)
	Scenery.column(self, 0.055, 0.78, Vector3(0, 0.39, 0), dark, 7)
	Scenery.column(self, 0.16, 0.05, Vector3(0, 0.02, 0), brass, 10)
	glass = Scenery.orb(self, 0.17, Vector3(0, 0.92, 0), Scenery.material(Color("#ffd98b"), 0.12))
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Scenery.column(self, 0.20, 0.05, Vector3(0, 1.10, 0), brass, 8)
	Scenery.orb(self, 0.045, Vector3(0, 1.15, 0), brass)
	halo = Scenery.ring(self, 0.34, 0.022, Vector3(0, 0.92, 0), Scenery.material(Color("#ffe6a8"), 0.6))
	halo.rotation.x = PI * 0.5
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp = OmniLight3D.new()
	lamp.light_color = Color("#ffd489")
	lamp.light_energy = 0.0
	lamp.omni_range = 5.0
	lamp.shadow_enabled = false
	lamp.position = Vector3(0, 0.95, 0)
	add_child(lamp)
	visible = false


## The island owns the flag, because it owns the checkpoint. The lantern only
## follows it, including a flip in the middle of a visit.
func wake(is_lit: bool) -> void:
	gate = is_lit
	if is_lit == lit:
		return
	lit = is_lit
	visible = lit
	lamp.light_energy = 0.55 if lit else 0.0
	if OS.is_debug_build():
		print("RETURN_LANTERN %s lit=%s at=%s" % [name, str(lit), str(spot.round())])


func tick(delta: float, child: Node3D) -> void:
	if not is_instance_valid(child):
		return
	var gap := child.global_position.distance_to(spot)
	if OS.is_debug_build():
		probe_clock += delta
		if gap < NEAR and probe_clock >= 0.5:
			probe_clock = 0.0
			print("RETURN_LANTERN_STATE lit=%s gate=%s dist=%.2f reached=%s" % [str(lit), str(gate), gap, str(reached)])
	if not lit:
		return
	clock += delta
	flare = maxf(0.0, flare - delta * 0.8)
	var pulse := 0.5 + 0.5 * sin(clock * 1.3)
	var warm := glass.material_override as StandardMaterial3D
	if warm != null:
		warm.emission_energy_multiplier = 0.55 + pulse * 0.25 + flare * 1.6
	lamp.light_energy = 0.55 + pulse * 0.15 + flare * 1.4
	halo.scale = Vector3.ONE * (1.0 + flare * 0.35)
	if reached:
		return
	if gap <= REACH:
		reached = true
		flare = 1.0
		spoke.emit(line)
		if OS.is_debug_build():
			print("RETURN_LANTERN %s reached at=%s" % [name, str(child.global_position.round())])


func is_lit() -> bool:
	return lit


func is_reached() -> bool:
	return reached


func point() -> Vector3:
	return spot
