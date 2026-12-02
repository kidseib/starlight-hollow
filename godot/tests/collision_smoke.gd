extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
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


func _check(result: bool, message: String) -> void:
        if result:
                print("PASS: ", message)
        else:
                errors += 1
                push_error(message)
