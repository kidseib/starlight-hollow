class_name NarrationLog
extends RefCounted

## Small, bounded record of narration lifecycle events for the developer
## console. It never affects playback; it only makes stale-cue bugs visible.

const LIMIT := 160

static var events: Array[Dictionary] = []


static func add(status: String, id: String, zone: String, source: String, reason := "") -> void:
    events.append({
        "status": status,
        "id": id,
        "zone": zone,
        "source": source,
        "reason": reason,
        "time": Time.get_ticks_msec(),
    })
    if events.size() > LIMIT:
        events.pop_front()


static func cancel_zone(zone: String, reason: String) -> void:
    add("cancelled", "", zone, "travel", reason)


static func describe(limit := 24) -> String:
    var lines: Array[String] = []
    var first := maxi(0, events.size() - limit)
    for i in range(first, events.size()):
        var event: Dictionary = events[i]
        lines.append("%6d ms  %-9s  %-24s  zone=%s  source=%s  %s" % [
            int(event.time), event.status, event.id, event.zone, event.source, event.reason,
        ])
    return "\n".join(lines) if not lines.is_empty() else "No narration events yet."
