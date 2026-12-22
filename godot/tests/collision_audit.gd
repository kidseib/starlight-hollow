extends SceneTree

## Walks every island and fails on collision that is not accounted for:
##   - a hidden prop that keeps solid collision the player can bump into
##   - a hidden quest target that can still be zapped
## Invisible bodies are expected only for ground/walkable colliders (named *col*)
## and ZapTarget ray targets, which are never meant to be seen.

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var flagged := 0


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
    await _complete_quests()
    print("Collision audit: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _complete_quests() -> void:
    # Hidden quest pieces must not keep a zappable collider behind them.
    for id: String in game.catalog.star_order:
        game._travel(id)
        await _frames(18)
        var quest: IslandQuest = game.island.quest
        if quest == null or quest.complete:
            continue
        print("ZONE ", id, " (quest complete)")
        for item: Dictionary in quest.definition.get("items", []):
            quest._on_item_zapped(item.id)
            quest._on_target_zapped()
        await _frames(4)
        _scan(game.island, game.island)


func _scan(node: Node, island: Node) -> void:
    if node is StaticBody3D:
        _audit_body(node as StaticBody3D, island)
    for child in node.get_children():
        _scan(child, island)


func _audit_body(body: StaticBody3D, island: Node) -> void:
    var path := str(island.get_path_to(body))
    if body is ZapTarget:
        if not body.is_visible_in_tree() and body.collision_layer != 0:
            _flag("HIDDEN ZAP TARGET " + path)
        return
    # 541: a camera-only occluder (layer 128, read by the chase cast alone) is not
    # play collision; hidden stage art and hidden batch sources keep theirs.
    if body.has_meta("camera_occluder"):
        return
    if body.is_visible_in_tree():
        return
    if path.to_lower().contains("col"):
        return
    _flag("HIDDEN COLLIDER %s children=%d" % [path, body.get_child_count()])


func _flag(message: String) -> void:
    errors += 1
    print(message)


func _frames(count: int) -> void:
    for i in count:
        await physics_frame
