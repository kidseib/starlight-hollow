class_name GroveAnswer
extends Node3D

## The far side of the Meadow's answer.
##
## The worn line ends with a gold hoop through the gate. Walking into the arch
## used to be the end of that idea: the child arrived in the Grove and the light
## they followed was gone. This is the same light, waiting five metres inside the
## Meadow arch's Grove side, so following it lands the child where it is and it
## answers: it swells and chimes when they reach it. One prop, no card, no key.

const BEYOND := 5.0
const HEIGHT := 2.2
const REACH := 2.6

var mote: MeshInstance3D
var halo: MeshInstance3D
var beam: MeshInstance3D
var lamp: OmniLight3D
var spot := Vector3.ZERO
var clock := 0.0
var reached := false
var flare := 0.0


func setup(arrival: Vector3, facing: float) -> void:
	# At the Grove arrival, not at its Meadow arch: the child lands at the island
	# spawn, so the light has to be the first thing ahead of them there.
	var forward := Vector3(-sin(facing), 0.0, -cos(facing))
	spot = arrival + forward * BEYOND
	spot.y = arrival.y + HEIGHT
	var gold := Scenery.material(Color("#ffd27a"), 1.0)
	mote = Scenery.orb(self, 0.5, spot, gold)
	mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo = Scenery.ring(self, 1.5, 0.10, spot, Scenery.material(Color("#ffce7e"), 0.9))
	halo.rotation = Vector3(PI * 0.5, facing, 0.0)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam = Scenery.column(self, 0.24, 3.0, spot - Vector3.UP * 1.4, Scenery.material(Color("#ffd98b"), 0.8), 7)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lamp = OmniLight3D.new()
	lamp.light_color = Color("#ffd489")
	lamp.light_energy = 2.0
	lamp.omni_range = 9.0
	lamp.shadow_enabled = false
	lamp.position = spot
	add_child(lamp)
	print("GROVE_ANSWER spot=%s" % str(spot.round()))


## Driven from the island's own tick, which is where the child is known.
func tick(delta: float, child: Node3D) -> void:
	clock += delta
	flare = maxf(0.0, flare - delta * 0.7)
	var lift := sin(clock * 1.7) * 0.12
	mote.global_position = spot + Vector3.UP * lift
	halo.global_position = mote.global_position
	var warm := mote.material_override as StandardMaterial3D
	if warm != null:
		warm.emission_energy_multiplier = 1.0 + sin(clock * 2.3) * 0.25 + flare * 1.8
	lamp.light_energy = 2.0 + flare * 2.0
	if reached or not is_instance_valid(child):
		return
	var gap := Vector2(child.global_position.x - spot.x, child.global_position.z - spot.z).length()
	if gap <= REACH:
		reached = true
		flare = 1.0
		print("GROVE_ANSWER reached at=%s" % str(child.global_position.round()))


func is_reached() -> bool:
	return reached


func point() -> Vector3:
	return spot
