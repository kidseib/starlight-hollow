class_name GroundProbe
extends RefCounted

## The terrain height under a point, and only the terrain.
##
## A plain downward ray from 60 m takes the first hit, which can be a tree, the
## welcome arch, a study station or the child's own body. A prop placed on that
## hit floats at eye height: at the spawn it was a worn-path disc 0.13 m from the
## camera, and its pale top filled the lower half of the first frame (11.33).
##
## Skip every collider whose name does not contain "Ground" and ask again. One
## place, so the next prop cannot repeat the bug.
static func height(node: Node3D, x: float, z: float, fallback := 0.0) -> float:
	var exclude: Array[RID] = []
	for attempt in 8:
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60.0, z), Vector3(x, -60.0, z), 1)
		ray.exclude = exclude
		var hit := node.get_world_3d().direct_space_state.intersect_ray(ray)
		if hit.is_empty():
			return fallback
		var collider := hit["collider"] as Node
		if collider == null or str(collider.name).contains("Ground"):
			return hit["position"].y
		exclude.append(collider.get_rid())
	return fallback
