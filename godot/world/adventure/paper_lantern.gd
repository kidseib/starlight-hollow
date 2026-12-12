class_name PaperLantern
extends RefCounted

## One paper lantern, built the same way everywhere the Meadow asks a child to
## light one: the return lantern beside the spawn path (`meadow_lantern.gd`) and
## the lantern on the pond's far bank (`meadow.gd`). 192 shipped a second copy of
## this geometry; the audit of 192 said one implementation, so these four builders
## are the only place the post, the cage, the paper globe and the warm material
## are written. Sizes are parameters; the look is not.
##
## The warm material is built when a lantern is built, never on the frame a child
## pays: the audit of 192 also found the pay frame allocating it.


static func post(parent: Node3D, height: float, radius: float, at: Vector3, wood: Material, brass: Material, ring_radius: float) -> MeshInstance3D:
	var shaft := Scenery.column(parent, radius, height, at + Vector3(0, height * 0.5, 0), wood, 7)
	Scenery.ring(parent, ring_radius, 0.03, at + Vector3(0, 0.05, 0), brass)
	return shaft


static func globe(parent: Node3D, radius: float, at: Vector3, soft: Material, stretch: float) -> MeshInstance3D:
	var orb := Scenery.orb(parent, radius, at, soft)
	orb.scale = Vector3(1.0, stretch, 1.0)
	return orb


## Four brass uprights around the paper and a cap. `inset` is the distance of an
## upright from the globe's centre, so a bigger globe gets a wider cage.
static func cage(parent: Node3D, inset: float, height: float, at: Vector3, brass: Material, thickness: float, cap_radius: float) -> void:
	for i in 4:
		var angle := TAU * float(i) / 4.0
		Scenery.box(parent, Vector3(thickness, height, thickness), at + Vector3(cos(angle) * inset, 0, sin(angle) * inset), brass)
	Scenery.column(parent, cap_radius, 0.09, at + Vector3(0, height * 0.5 + 0.05, 0), brass, 8)


## The lit paper. Built once at lantern build time and swapped in on payment.
static func warm_paper(energy := 0.55) -> StandardMaterial3D:
	var warm := Scenery.material(Color("#ffd08a"), 0.5)
	warm.emission_enabled = true
	warm.emission = Color("#ffb968")
	warm.emission_energy_multiplier = energy
	return warm


static func cold_paper() -> StandardMaterial3D:
	return Scenery.material(Color("#6b5540"), 0.02)


static func wood() -> StandardMaterial3D:
	return Scenery.material(Color("#6b4a34"))


static func brass() -> StandardMaterial3D:
	return Scenery.material(Color("#a67c46"), 0.05)
