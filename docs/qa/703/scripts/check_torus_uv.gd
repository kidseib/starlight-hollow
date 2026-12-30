extends SceneTree

## Piece 703: print how Godot's TorusMesh lays out vertex positions against
## ARRAY_TEX_UV.y, so the hoop's emission gradient shades the right side of the
## tube. Headless: run with --script this file, --headless.

func _init() -> void:
	var tm := TorusMesh.new()
	tm.inner_radius = 0.64
	tm.outer_radius = 0.92
	tm.rings = 24
	tm.ring_segments = 8
	var arrays: Array = tm.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var mid := (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
	var tube := (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
	print("TORUSUV verts=%d uvs=%d mid=%.3f tube=%.3f" % [verts.size(), uvs.size(), mid, tube])
	for i in range(0, mini(verts.size(), 12)):
		var v: Vector3 = verts[i]
		var r := Vector2(v.x, v.z).length()
		var dy := v.y
		var dr := r - mid
		var side := "?"
		if absf(dy) > absf(dr) * 0.7:
			side = "top" if dy > 0.0 else "under"
		else:
			side = "outer" if dr > 0.0 else "inner"
		print("TORUSUV i=%d uv=(%.3f,%.3f) y=%.4f dr=%.4f side=%s" % [i, uvs[i].x, uvs[i].y, dy, dr, side])
	quit(0)
