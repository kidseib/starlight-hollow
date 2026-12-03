extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    game = GAME.instantiate()
    game.save_base = "user://collision-audit-%d" % Time.get_ticks_usec()
    root.add_child(game)
    await _frames(5)
    game._begin_play()
    await _frames(8)
    for id: String in game.catalog.star_order:
        game._travel(id)
        await _frames(24)
        print("ZONE ", id)
        _scan(game.island, game.island)
    quit(0)


func _scan(node: Node, island: Node) -> void:
    if node is StaticBody3D:
        var meshes: Array[Node] = node.find_children("*", "MeshInstance3D", true, false)
        var visible := false
        for mesh: Node in meshes:
            if (mesh as MeshInstance3D).is_visible_in_tree():
                visible = true
                break
        if not visible:
            print("INVISIBLE ", island.get_path_to(node), " children=", node.get_child_count())
    for child in node.get_children():
        _scan(child, island)


func _frames(count: int) -> void:
    for i in count:
        await physics_frame
