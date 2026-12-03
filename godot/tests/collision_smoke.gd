extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var wonder_heard: Array = []
var base := "user://collision-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        await _frames(4)
        game._begin_play()
        await _frames(8)

        var pond_rims: Array = game.world.find_children("PondRim*", "StaticBody3D", true, false)
        _check(pond_rims.size() >= 20, "The pond edge has a continuous solid rim")
        _check(_has_solid(game.station), "The meadow shape station has a solid base")
        for lesson: LessonStation in game.island.lessons:
                _check(_has_solid(lesson), "Meadow sign is solid: " + lesson.definition.id)

        for id: String in game.catalog.star_order:
                game._travel(id)
                await _frames(24)
                var scenery: StorybookScenery = null
                for child in game.island.get_children():
                        if child is StorybookScenery:
                                scenery = child
                                break
                _check(scenery != null, "Island scenery exists in " + id)
                if scenery:
                        var solids := 0
                        for child in scenery.get_children():
                                if child is StaticBody3D:
                                        solids += 1
                        _check(solids >= 24, "Authored trees and rocks are solid in %s (%d)" % [id, solids])
                _check(_has_solid(game.island.landmark), "Island landmark is solid in " + id)
                _check(game.island.landmark_target is ZapTarget and not game.island.wonder_line.is_empty(), "Landmark has a spoken wonder in " + id)
                if id == "grove":
                        game.island.narrated.connect(_on_wonder)
                        game.island.landmark_target.zap()
                        await _frames(2)
                        _check(wonder_heard.size() == 2 and wonder_heard[0] == "landmark-grove", "Zapping a landmark speaks its wonder")
                for curio in game.island.curios:
                        _check(_has_solid(curio.model), "Curio is solid in %s: %s" % [id, curio.spec.get("kind", "curio")])
                        if curio.spec.kind == "stone":
                                continue
                        var zappable := false
                        for offset in [Vector3(0, 0.2, 4), Vector3(4, 0.2, 0), Vector3(-4, 0.2, 0), Vector3(0, 0.2, -4)]:
                                var from: Vector3 = curio.target.global_position + offset
                                var query := PhysicsRayQueryParameters3D.create(from, curio.target.global_position, 3)
                                var hit: Dictionary = game.island.get_world_3d().direct_space_state.intersect_ray(query)
                                if hit.get("collider") == curio.target:
                                        zappable = true
                                        break
                        _check(zappable, "Curio stays zappable in " + id)
                for gate in game.island.gate_items.values():
                        _check(gate.target is StaticBody3D and gate.target.collision_layer == 2,
                                "Hidden gate has a zappable body in " + id)
                for lesson: LessonStation in game.island.lessons:
                        _check(_has_solid(lesson), "Island sign is solid in " + id + ": " + lesson.definition.id)

                var radius := float(game.island.definition.radius)
                game.explorer.position = Vector3(0, 6, radius + 20.0)
                await _frames(3)
                _check(Vector2(game.explorer.position.x, game.explorer.position.z).length() <= radius,
                        "The island boundary returns the explorer in " + id)

        for id: String in game.catalog.star_order:
                game.progress.stars[id] = true
        game.progress.ended = true
        game.progress.write()
        game._travel("grove")
        await _frames(24)
        _check(is_instance_valid(game.island.return_lantern) and _has_solid(game.island.return_lantern),
                "The return lantern has a solid post")

        game.queue_free()
        await process_frame
        print("Collision smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _has_solid(node: Node) -> bool:
        if node == null or not is_instance_valid(node):
                return false
        return not node.find_children("*", "StaticBody3D", true, false).is_empty()


func _frames(count: int) -> void:
        for i in count:
                await physics_frame


func _on_wonder(line: Array) -> void:
        wonder_heard = line


func _check(result: bool, message: String) -> void:
        if result:
                print("PASS: ", message)
        else:
                errors += 1
                push_error(message)
