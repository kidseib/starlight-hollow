class_name NarrationLog
extends RefCounted

## Small, bounded record of narration lifecycle events for the developer
## console. It never affects playback; it only makes stale-cue bugs visible.

const LIMIT := 160

static var events: Array[Dictionary] = []
static var last_played := ""
static var _log_path := ""


static func add(status: String, id: String, zone: String, source: String, reason := "") -> void:
    if status == "playing" and not id.is_empty():
        last_played = id
    var event := {
        "status": status,
        "id": id,
        "zone": zone,
        "source": source,
        "reason": reason,
        "time": Time.get_ticks_msec(),
    }
    events.append(event)
    _append(event)
    if events.size() > LIMIT:
        events.pop_front()


static func cancel_zone(zone: String, reason: String) -> void:
    add("cancelled", "", zone, "travel", reason)


static func _append(event: Dictionary) -> void:
    if _log_path.is_empty():
        _log_path = StoragePaths.log_dir().path_join("narration-%d.log" % Time.get_unix_time_from_system())
    DirAccess.make_dir_recursive_absolute(_log_path.get_base_dir())
    var file := FileAccess.open(_log_path, FileAccess.READ_WRITE)
    if file == null:
        return
    file.seek_end()
    file.store_line(JSON.stringify(event))
    file.close()


static func describe(limit := 24) -> String:
    var lines: Array[String] = []
    var first := maxi(0, events.size() - limit)
    for i in range(first, events.size()):
        var event: Dictionary = events[i]
        lines.append("%6d ms  %-9s  %-24s  zone=%s  source=%s  %s" % [
            int(event.time), event.status, event.id, event.zone, event.source, event.reason,
        ])
    return "\n".join(lines) if not lines.is_empty() else "No narration events yet."
