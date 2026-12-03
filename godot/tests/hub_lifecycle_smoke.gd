extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0


func _initialize() -> void:
    call_deferred("_run")


func _run() -> void:
    game = GAME.instantiate()
    game.save_base = "user://hub-lifecycle-%d" % Time.get_ticks_usec()
    root.add_child(game)
    await _frames(5)
    game._begin_play()
    await _frames(8)
    _check(_active_bodies(game.station) == 0 and _active_bodies(game.market) == 0,
        "Opening-gated hub objects start without invisible collision")
    var hub_audio := AudioStreamPlayer.new()
    hub_audio.stream = load("res://assets/adventure_voice/station-prompt-a8b44dc8.ogg")
    game.station.add_child(hub_audio)
    hub_audio.play()
    game._set_hub_object_active(game.station, false)
    await _frames(2)
    _check(not hub_audio.playing, "Hiding a hub object stops its audio player")
    hub_audio.queue_free()
    game._set_hub_object_active(game.station, true)
    await _frames(2)
    for beam: Dictionary in game.catalog.zones["meadow"].opening.sunbeams:
        game.progress.discoveries[beam.id] = true
    game._set_opening_visibility()
    await _frames(4)
    _check(_active_bodies(game.market) > 0, "The hub market has solid objects at home")
    _check(_active_bodies(game.station) > 0, "The hub shape station is solid at home")
    _check(_target_layers(game.station) == game.station.pad_nodes.size(), "Answer tiles keep their target layer at home")

    for id: String in game.catalog.star_order:
        game._travel(id)
        await _frames(18)
        _check(game.island.id == id, "Travelled to " + id)
        _check(not game.station.visible and not game.market.visible, "Hub visuals are hidden in " + id)
        _check(_active_bodies(game.station) == 0, "Hub station collision is disabled in " + id)
        _check(_active_bodies(game.market) == 0, "Hub market collision is disabled in " + id)
        _check(_active_bodies(game.garden) == 0, "Hub garden collision is disabled in " + id)
        _check(_active_areas(game.station) == 0, "Hub triggers are disabled in " + id)
        _check(_active_bodies(game.island.landmark) > 0, "The island landmark stays solid in " + id)

    game._travel("meadow")
    await _frames(18)
    var world_body: StaticBody3D
    for body in game.world.find_children("*", "StaticBody3D", true, false):
        if body.collision_layer != 0:
            world_body = body
            break
    if world_body:
        var saved_layer := world_body.collision_layer
        game.world.set_active(false)
        await _frames(2)
        _check(world_body.collision_layer == 0, "Meadow world collision hides with the hub")
        game.world.set_active(true)
        await _frames(2)
        _check(world_body.collision_layer == saved_layer, "Meadow world restores its original collision layer")
    _check(game.station.visible == game.progress.opening_ready(), "The hub station returns with the correct opening state")
    _check(_active_bodies(game.station) > 0, "The hub station becomes solid again")
    _check(_active_bodies(game.market) > 0, "The hub market becomes solid again")
    _check(_target_layers(game.station) == game.station.pad_nodes.size(), "Answer tiles keep their target layer after returning home")

    game.queue_free()
    await process_frame
    print("Hub lifecycle smoke: %d failure(s)" % errors)
    quit(1 if errors else 0)


func _active_bodies(node: Node) -> int:
    if not is_instance_valid(node):
        return 0
    var count := 0
    for body: StaticBody3D in node.find_children("*", "StaticBody3D", true, false):
        if body.collision_layer != 0:
            count += 1
    return count




func _target_layers(node: Node) -> int:
    if not is_instance_valid(node):
        return 0
    var count := 0
    for pad in node.pad_nodes:
        if pad.collision_layer == 2:
            count += 1
    return count


func _active_areas(node: Node) -> int:
    if not is_instance_valid(node):
        return 0
    var count := 0
    for area: Area3D in node.find_children("*", "Area3D", true, false):
        if area.monitoring:
            count += 1
    return count


func _frames(count: int) -> void:
    for i in count:
        await physics_frame


func _check(result: bool, message: String) -> void:
    if result:
        print("PASS: ", message)
    else:
        errors += 1
        push_error(message)
