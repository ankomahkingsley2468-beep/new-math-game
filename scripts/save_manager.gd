extends RefCounted
class_name SaveManager

const SAVE_PATH := "user://uma_save.cfg"

static func load_data() -> Dictionary:
    var cfg := ConfigFile.new()
    var err := cfg.load(SAVE_PATH)
    if err != OK:
        return _default_data()
    return {
        "coins": int(cfg.get_value("progress", "coins", 0)),
        "completed": cfg.get_value("progress", "completed", []),
        "inventory": cfg.get_value("progress", "inventory", []),
        "class_index": int(cfg.get_value("learner", "class_index", 0)),
        "level_index": int(cfg.get_value("learner", "level_index", 0)),
        "player_name": str(cfg.get_value("learner", "player_name", "Explorer")),
        "role": str(cfg.get_value("learner", "role", "Student")),
        "school_mode": bool(cfg.get_value("learner", "school_mode", false)),
        "school_code": str(cfg.get_value("learner", "school_code", "")),
        "family": cfg.get_value("learner", "family", []),
        "assignments": cfg.get_value("school", "assignments", []),
        "world_day": int(cfg.get_value("world", "day", 1)),
        "morality": int(cfg.get_value("world", "morality", 50)),
        "weather": str(cfg.get_value("world", "weather", "Sunny")),
        "market_index": int(cfg.get_value("world", "market_index", 100)),
        "npc_memory": cfg.get_value("world", "npc_memory", {})
    }

static func _default_data() -> Dictionary:
    return {
        "coins": 0, "completed": [], "inventory": [],
        "class_index": 0, "level_index": 0, "player_name": "Explorer",
        "role": "Student", "school_mode": false, "school_code": "",
        "world_day": 1, "morality": 50, "weather": "Sunny",
        "market_index": 100, "npc_memory": {}, "family": [], "assignments": []
    }

static func save_data(data: Dictionary) -> Error:
    var cfg := ConfigFile.new()
    cfg.set_value("progress", "coins", data.get("coins", 0))
    cfg.set_value("progress", "completed", data.get("completed", []))
    cfg.set_value("progress", "inventory", data.get("inventory", []))
    cfg.set_value("learner", "class_index", data.get("class_index", 0))
    cfg.set_value("learner", "level_index", data.get("level_index", 0))
    cfg.set_value("learner", "player_name", data.get("player_name", "Explorer"))
    cfg.set_value("learner", "role", data.get("role", "Student"))
    cfg.set_value("learner", "school_mode", data.get("school_mode", false))
    cfg.set_value("learner", "school_code", data.get("school_code", ""))
    cfg.set_value("learner", "family", data.get("family", []))
    cfg.set_value("school", "assignments", data.get("assignments", []))
    cfg.set_value("world", "day", data.get("world_day", 1))
    cfg.set_value("world", "morality", data.get("morality", 50))
    cfg.set_value("world", "weather", data.get("weather", "Sunny"))
    cfg.set_value("world", "market_index", data.get("market_index", 100))
    cfg.set_value("world", "npc_memory", data.get("npc_memory", {}))
    return cfg.save(SAVE_PATH)

static func export_progress(data: Dictionary) -> String:
    var lines := PackedStringArray()
    lines.append("ULTIMATE MATHS ADVENTURE - LEARNER REPORT")
    lines.append("Learner: " + str(data.get("player_name", "Explorer")))
    lines.append("Role: " + str(data.get("role", "Student")))
    lines.append("Coins: " + str(data.get("coins", 0)))
    lines.append("Missions completed: " + str(data.get("completed", []).size()))
    lines.append("Class: " + str(data.get("class_index", 0) + 1))
    lines.append("Level: " + str(data.get("level_index", 0) + 1))
    lines.append("Community score: " + str(data.get("morality", 50)))
    lines.append("World day: " + str(data.get("world_day", 1)))
    lines.append("Generated offline by ULTIMATE MATHS ADVENTURE")
    return "\n".join(lines)
