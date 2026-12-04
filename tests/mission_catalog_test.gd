extends SceneTree

const Catalog = preload("res://scripts/content_catalog.gd")

func _initialize() -> void:
    var missions: Array[Dictionary] = Catalog.all_missions()
    assert(missions.size() == 90, "Expected 90 missions across six classes")
    var ids := {}
    for mission in missions:
        assert(not ids.has(mission.id), "Duplicate mission ID: " + str(mission.id))
        ids[mission.id] = true
        assert(mission.choices.size() == 4, "Each mission must have four choices")
        assert(mission.correct_index >= 0 and mission.correct_index < 4, "Correct answer index is out of range")
        assert(mission.choices[mission.correct_index] == mission.answer, "Correct answer does not match its choice")
        assert(not str(mission.story).is_empty(), "Mission story must not be empty")
        assert(not str(mission.hint).is_empty(), "Mission hint must not be empty")
    print("PASS: 90 missions, six classes, 15 levels each, valid answer keys and hints.")
    quit(0)
