extends RefCounted
class_name WorldSimulation

static func advance_day(profile: Dictionary) -> Dictionary:
    profile.world_day = int(profile.get("world_day", 1)) + 1
    var weather_options := ["Sunny", "Cloudy", "Light rain", "Breezy"]
    profile.weather = weather_options[randi_range(0, weather_options.size() - 1)]
    profile.market_index = clampi(int(profile.get("market_index", 100)) + randi_range(-4, 5), 80, 125)
    var memories: Dictionary = profile.get("npc_memory", {})
    var npc_names := ["Ama the trader", "Kojo the builder", "Esi the farmer", "Yaw the driver"]
    var npc: String = npc_names[(int(profile.world_day) - 1) % npc_names.size()]
    memories[npc] = "Remembered your visit on town day %d." % int(profile.world_day)
    profile.npc_memory = memories
    return {
        "day": int(profile.world_day),
        "weather": str(profile.weather),
        "market_index": int(profile.market_index),
        "npc": npc,
        "memory": str(memories[npc])
    }

static func describe_town(profile: Dictionary) -> String:
    var memories: Dictionary = profile.get("npc_memory", {})
    var remembered := "The townspeople are getting to know you."
    if not memories.is_empty():
        var last_key: String = memories.keys()[memories.keys().size() - 1]
        remembered = str(last_key) + " remembers your earlier visit."
    return "Town day %d. Weather: %s. Market price index: %d. %s" % [
        int(profile.get("world_day", 1)),
        str(profile.get("weather", "Sunny")),
        int(profile.get("market_index", 100)),
        remembered
    ]
