extends SceneTree

## 308: the built Meadow, read surface by surface, so the lavender frieze band
## can be named by node, surface and albedo instead of by eye. Read only.

const GAME := preload("res://world/meadow.tscn")

var game


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = "user://qa-308-surfaces-%d" % Time.get_ticks_usec()
        root.add_child(game)
        for i in 8:
                await physics_frame
        game._begin_play()
        for i in 8:
                await physics_frame
        game._travel("meadow")
        for i in 10:
                await physics_frame
        var seen := 0
        var all: Array = game.find_children("*", "MeshInstance3D", true, false)
        print("ALLMESH ", all.size())
        for node in all:
                var item := node as MeshInstance3D
                var path := String(game.get_path_to(item))
                if not path.contains("VillageStall"):
                        continue
                seen += 1
                if seen > 90:
                        break
                var mesh := item.mesh
                if mesh == null:
                        continue
                var box := item.global_transform * item.get_aabb()
                for s in mesh.get_surface_count():
                        var mat := item.get_surface_override_material(s) as StandardMaterial3D
                        var src := mesh.surface_get_material(s) as StandardMaterial3D
                        var name := (mat.resource_name if mat != null else (src.resource_name if src != null else "?"))
                        var albedo := (mat.albedo_color if mat != null else (src.albedo_color if src != null else Color.BLACK))
                        print("SURF path=%s surf=%d name=%s albedo=%s y=%.2f..%.2f x=%.2f..%.2f" % [
                                path, s, name, str(albedo),
                                box.position.y, box.end.y, box.position.x, box.end.x])
        print("MESHES ", seen)
        quit()
