extends SceneTree

const GAME := preload("res://world/meadow.tscn")
var game
var explorer: Explorer


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = "user://quest-tour-%d" % Time.get_ticks_usec()
        root.add_child(game)
        explorer = game.explorer
        game._enter()
        if is_instance_valid(game.cinematic) and game.cinematic.playing:
                game.cinematic.finish()
        await _frames(5)
        for id: String in game.catalog.star_order:
                game.progress.stars[id] = true
        game.island.refresh_portals()
        game.progress.stars.clear()
        game._refresh_status()
        for id in ["grove", "falls", "peaks", "words", "cove"]:
                game._travel(id)
                await _frames(20)
                var quest: IslandQuest = game.island.quest
                if quest and is_instance_valid(quest.target_node):
                        var target := quest.target_node.global_position
                        explorer.position = target + Vector3(0, 1.2, 8.5)
                        await _frames(3)
                        _aim(target + Vector3(0, 1.0, 0))
                        await _frames(8)
                        await RenderingServer.frame_post_draw
                        var path := "/tmp/quest_tour_%s.png" % id
                        var result := root.get_texture().get_image().save_png(path)
                        print("CAPTURE", path, result)
        game.explorer.set_active(false)
        game.queue_free()
        await process_frame
        quit(0)


func _aim(point: Vector3) -> void:
        var offset := point - explorer.camera.global_position
        explorer.rotation.y = atan2(-offset.x, -offset.z)
        explorer.camera.rotation.x = atan2(offset.y, Vector2(offset.x, offset.z).length())


func _frames(count: int) -> void:
        for i in count:
                await physics_frame
