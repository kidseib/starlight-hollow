extends SceneTree

## 308: where each surface sits on the stall, so the frieze band can be told
## apart from the awning. Read only.


func _initialize() -> void:
        for path in ["res://assets/models/meadow-village-stall.glb", "res://assets/models/meadow-village-stall-special.glb"]:
                print("SCENE ", path)
                var packed := load(path) as PackedScene
                var root_node := packed.instantiate()
                for node in root_node.find_children("*", "MeshInstance3D", true, false):
                        var item := node as MeshInstance3D
                        if item.mesh == null:
                                continue
                        print("  MESH %s xform_pos=%s" % [item.name, str(item.global_position)])
                        for s in item.mesh.get_surface_count():
                                var arrays := item.mesh.surface_get_arrays(s)
                                var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
                                var lo := Vector3(INF, INF, INF)
                                var hi := Vector3(-INF, -INF, -INF)
                                for v in verts:
                                        lo = lo.min(v)
                                        hi = hi.max(v)
                                var mat := item.mesh.surface_get_material(s) as StandardMaterial3D
                                var mid := (lo + hi) * 0.5
                                print("    s%d %-16s verts=%-5d lo=%s hi=%s mid_y=%.2f" % [
                                        s, mat.resource_name if mat != null else "?", verts.size(),
                                        str(lo.round()), str(hi.round()), mid.y])
                root_node.free()
        quit()
