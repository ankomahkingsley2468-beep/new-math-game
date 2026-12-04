extends SceneTree

const Save = preload("res://scripts/save_manager.gd")
const World = preload("res://scripts/world_simulation.gd")
const Story = preload("res://scripts/story_engine.gd")
const Catalog = preload("res://scripts/content_catalog.gd")
const GameScript = preload("res://scripts/game.gd")
const WorldBuilderScript = preload("res://scripts/world_builder.gd")
const PlayerControllerScript = preload("res://scripts/player_controller.gd")

func _initialize() -> void:
    var data := {
        "coins": 125,
        "completed": ["C1-L01", "C1-L02"],
        "inventory": ["Learning Book"],
        "class_index": 2,
        "level_index": 4,
        "player_name": "Test Explorer",
        "role": "Student",
        "school_mode": true,
        "school_code": "UMA-1234",
        "family": ["Parent"],
        "assignments": [{"class": 2, "level": 3}],
        "world_day": 4,
        "morality": 65,
        "weather": "Sunny",
        "market_index": 101,
        "npc_memory": {"Ama the trader": "Test memory"}
    }
    assert(Save.save_data(data) == OK, "SaveManager should save learner data")
    var loaded := Save.load_data()
    assert(loaded.coins == 125, "Coins should survive save/load")
    assert(loaded.completed.size() == 2, "Completed missions should survive save/load")
    assert(loaded.player_name == "Test Explorer", "Learner name should survive save/load")
    assert(loaded.school_code == "UMA-1234", "School code should survive save/load")
    assert(loaded.assignments.size() == 1, "Assignments should survive save/load")

    var before_day := int(loaded.world_day)
    var day_result := World.advance_day(loaded)
    assert(int(loaded.world_day) == before_day + 1, "World day should advance")
    assert(day_result.has("weather") and day_result.has("npc"), "World simulation should return weather and NPC activity")

    var before_score := int(loaded.morality)
    var choice_result := Story.resolve_community_choice("share", loaded)
    assert(int(loaded.morality) == mini(100, before_score + 3), "Sharing should improve community score")
    assert(not choice_result.is_empty(), "Story choice should return feedback")

    var report := Save.export_progress(loaded)
    assert(report.contains("Test Explorer"), "Exported report should include learner name")
    assert(report.contains("Missions completed"), "Exported report should include mission progress")

    print("PASS: offline save/load, school assignments, world day, story choice and learner report.")
    quit(0)
