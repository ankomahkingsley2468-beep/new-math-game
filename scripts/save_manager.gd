extends RefCounted
class_name SaveManager

const SAVE_PATH := "user://uma_save.cfg"

static func load_data() -> Dictionary:
    var cfg := ConfigFile.new()
    var err := cfg.load(SAVE_PATH)
    if err != OK:
        return {"coins": 0, "completed": [], "class_index": 0, "level_index": 0, "player_name": "Explorer", "role": "Student", "school_mode": false, "world_day": 1, "morality": 50, "family": []}
    return {
        "coins": int(cfg.get_value("progress", "coins", 0)),
        "completed": cfg.get_value("progress", "completed", []),
        "class_index": int(cfg.get_value("learner", "class_index", 0)),
        "level_index": int(cfg.get_value("learner", "level_index", 0)),
        "player_name": str(cfg.get_value("learner", "player_name", "Explorer")),
        "role": str(cfg.get_value("learner", "role", "Student")),
        "school_mode": bool(cfg.get_value("learner", "school_mode", false)),
        "world_day": int(cfg.get_value("world", "day", 1)),
        "morality": int(cfg.get_value("world", "morality", 50)),
        "family": cfg.get_value("learner", "family", [])
    }

static func save_data(data: Dictionary) -> Error:
    var cfg := ConfigFile.new()
    cfg.set_value("progress", "coins", data.get("coins", 0))
    cfg.set_value("progress", "completed", data.get("completed", []))
    cfg.set_value("learner", "class_index", data.get("class_index", 0))
    cfg.set_value("learner", "level_index", data.get("level_index", 0))
    cfg.set_value("learner", "player_name", data.get("player_name", "Explorer"))
    cfg.set_value("learner", "role", data.get("role", "Student"))
    cfg.set_value("learner", "school_mode", data.get("school_mode", false))
    cfg.set_value("learner", "family", data.get("family", []))
    cfg.set_value("world", "day", data.get("world_day", 1))
    cfg.set_value("world", "morality", data.get("morality", 50))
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
    lines.append("Generated offline by ULTIMATE MATHS ADVENTURE")
    return "\n".join(lines)
